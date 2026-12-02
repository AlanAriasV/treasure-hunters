import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum EnemyType {
  crabby('crabby'),
  fierceTooth('fierce-tooth'),
  pinkStar('pink-star');

  const EnemyType(this.tiledName);

  final String tiledName;

  bool get isCrabby => this == crabby;
  bool get isFierceTooth => this == fierceTooth;
  bool get isPinkStar => this == pinkStar;

  static EnemyType fromString(String val) {
    final String normalized = val.trim().toLowerCase();
    return values.firstWhere(
      (EnemyType et) => et.tiledName == normalized || et.name.toLowerCase() == normalized,
      orElse: () {
        final List<String> names = values.map((EnemyType et) => '"${et.tiledName}"').toList();
        final String last = names.removeLast();
        throw 'The value "$val" is not allowed, must be ${names.join(', ')} or $last';
      },
    );
  }
}

mixin Enemy on PositionComponent, HasGameReference<TreasureHuntersGame>, RiverpodMixin, GameAudioMixin {
  static const double defaultActivationMargin = 32.0;

  bool isPeacefulIdle = false;

  void enterIdleMode() {
    isPeacefulIdle = true;
  }

  double get activationMargin => defaultActivationMargin;

  Rect get activeWorldArea => game.camera.visibleWorldRect.inflate(activationMargin);

  bool get isWithinActiveArea => activeWorldArea.overlaps(toAbsoluteRect());

  LevelWorld? get levelWorld => parent is LevelWorld ? parent as LevelWorld : findParent<LevelWorld>();

  List<CollisionBlock> get _worldCollisionBlocks => levelWorld?.collisionBlocks ?? <CollisionBlock>[];

  static Enemy? fromTiled(TiledObject object) {
    final EnemyType type = EnemyType.fromString(object.name);

    return switch (type) {
      EnemyType.crabby => Crabby.fromTiled(object),
      EnemyType.fierceTooth => FierceTooth.fromTiled(object),
      EnemyType.pinkStar => PinkStar.fromTiled(object),
    };
  }

  void vanishAndRemove({
    required Sprite lastFrameSprite,
    required Vector2 localPivot,
    bool spawnParticles = true,
  }) {
    if (isWithinActiveArea) playSfx(Assets.audios.sfx.enemies.vanish);

    final Component? container = parent;
    if (container != null) {
      final bool flipped = isFlippedHorizontally;
      final double pivotOffsetX = (localPivot.x - size.x / 2) * (flipped ? -1.0 : 1.0);
      final Vector2 worldPivot = Vector2(position.x + pivotOffsetX, position.y - size.y + localPivot.y);

      container.add(
        EnemyVanishEffect(
          sprite: lastFrameSprite,
          spriteSize: size.clone(),
          localPivot: localPivot.clone(),
          position: worldPivot,
          isFlipped: flipped,
          spawnParticles: spawnParticles,
          priority: priority,
        ),
      );
    }

    removeFromParent();
  }

  CaptainClownNose? findPlayer() {
    final LevelWorld? world = levelWorld;
    if (world == null) return null;

    final CaptainClownNose player = world.player;
    if (!player.isMounted || player.isDead) return null;

    return player;
  }

  bool hasGroundAhead({
    required Rect bodyRect,
    required HorizontalDirection direction,
    double lookAhead = 4.0,
    double dropTolerance = 6.0,
  }) {
    if (direction.isNone) return false;

    final double probeX = direction.isRight ? bodyRect.right + lookAhead : bodyRect.left - lookAhead;

    for (final CollisionBlock block in _worldCollisionBlocks) {
      final Rect blockRect = block.toAbsoluteRect();
      if (probeX < blockRect.left || probeX > blockRect.right) continue;

      if ((blockRect.top - bodyRect.bottom).abs() <= dropTolerance) return true;
    }

    return false;
  }

  bool canJumpSameLevelGap({
    required Rect bodyRect,
    required HorizontalDirection direction,
    double maxGapWidth = 68.0,
    double maxElevationDelta = 4.0,
    double clearanceHeight = 24.0,
  }) {
    if (direction.isNone) return false;

    final List<CollisionBlock> blocks = _worldCollisionBlocks;

    // Ensure overhead space is clear before attempting a hop.
    final Rect headroomRect = Rect.fromLTRB(
      bodyRect.left + 2.0,
      bodyRect.top - clearanceHeight,
      bodyRect.right - 2.0,
      bodyRect.top,
    );
    for (final CollisionBlock wall in blocks) {
      if (wall.isPlatform) continue;
      if (wall.toAbsoluteRect().overlaps(headroomRect)) return false;
    }

    for (final CollisionBlock landing in blocks) {
      final Rect landingRect = landing.toAbsoluteRect();
      if ((landingRect.top - bodyRect.bottom).abs() > maxElevationDelta) continue;

      final double gapWidth = direction.isRight ? landingRect.left - bodyRect.right : bodyRect.left - landingRect.right;
      if (gapWidth <= 0.0 || gapWidth > maxGapWidth) continue;

      final double spanLeft = direction.isRight ? bodyRect.left : landingRect.right - 2.0;
      final double spanRight = direction.isRight ? landingRect.left + 2.0 : bodyRect.right;
      final Rect jumpCorridor = Rect.fromLTRB(
        spanLeft,
        bodyRect.top - clearanceHeight,
        spanRight,
        bodyRect.bottom - 2.0,
      );

      bool blockedByWall = false;
      for (final CollisionBlock wall in blocks) {
        if (wall.isPlatform || wall == landing) continue;
        if (wall.toAbsoluteRect().overlaps(jumpCorridor)) {
          blockedByWall = true;
          break;
        }
      }

      if (!blockedByWall) return true;
    }

    return false;
  }

  bool hasLineOfSightTo({required Rect fromRect, required Rect targetRect}) {
    final Offset p1 = fromRect.center;
    final Offset p2 = targetRect.center;
    if (p1 == p2) return true;

    for (final CollisionBlock block in _worldCollisionBlocks) {
      if (block.isPlatform) continue;
      if (_segmentIntersectsRect(p1, p2, block.toAbsoluteRect())) return false;
    }

    return true;
  }

  bool canDetectPlayer({
    required Rect bodyRect,
    CaptainClownNose? player,
    double horizontalRange = 180.0,
    double verticalTolerance = 48.0,
    bool requireLineOfSight = true,
  }) {
    final CaptainClownNose? target = player ?? findPlayer();
    if (target == null) return false;

    final Rect playerRect = target.hitbox.isMounted ? target.hitbox.toAbsoluteRect() : target.toAbsoluteRect();
    if ((playerRect.center.dx - bodyRect.center.dx).abs() > horizontalRange) return false;
    if ((playerRect.center.dy - bodyRect.center.dy).abs() > verticalTolerance) return false;

    if (!requireLineOfSight) return true;
    return hasLineOfSightTo(fromRect: bodyRect, targetRect: playerRect);
  }

  bool _segmentIntersectsRect(Offset p1, Offset p2, Rect rect) {
    final double dx = p2.dx - p1.dx;
    final double dy = p2.dy - p1.dy;

    double tMin = 0.0;
    double tMax = 1.0;

    if (dx.abs() < 1e-6) {
      if (p1.dx < rect.left || p1.dx > rect.right) return false;
    } else {
      final double invDx = 1.0 / dx;
      double t1 = (rect.left - p1.dx) * invDx;
      double t2 = (rect.right - p1.dx) * invDx;
      if (t1 > t2) {
        final double tmp = t1;
        t1 = t2;
        t2 = tmp;
      }
      if (t1 > tMin) tMin = t1;
      if (t2 < tMax) tMax = t2;
      if (tMin > tMax) return false;
    }

    if (dy.abs() < 1e-6) {
      if (p1.dy < rect.top || p1.dy > rect.bottom) return false;
    } else {
      final double invDy = 1.0 / dy;
      double t1 = (rect.top - p1.dy) * invDy;
      double t2 = (rect.bottom - p1.dy) * invDy;
      if (t1 > t2) {
        final double tmp = t1;
        t1 = t2;
        t2 = tmp;
      }
      if (t1 > tMin) tMin = t1;
      if (t2 < tMax) tMax = t2;
      if (tMin > tMax) return false;
    }

    return true;
  }
}
