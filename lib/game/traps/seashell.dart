import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum _SeashellState { bite, closing, destroyed, fire, hit, idle, opening }

class Seashell extends SpriteAnimationGroupComponent<_SeashellState>
    with
        HasGameReference<TreasureHuntersGame>,
        RiverpodMixin,
        GameAudioMixin,
        CollisionCallbacks,
        Trap,
        DamageableMixin,
        HazardMixin {
  new({required this.direction, required super.position}) : super(size: Vector2(48, 38), anchor: Anchor.bottomCenter);

  factory Seashell.fromTiled(TiledObject object) {
    final String facingStr = object.properties.getValue<String>('facing') ?? HorizontalDirection.left.name;
    final HorizontalDirection direction = HorizontalDirection.fromString(facingStr);

    return Seashell(
      direction: direction,
      position: Vector2(object.position.x + object.size.x / 2, object.position.y + object.size.y),
    );
  }

  static const double _fireInterval = 3.5;
  static const double _meleeRange = 64.0;
  static const double _biteDamage = 25.0;
  static const double _openCloseStepTime = 0.06;
  static const double _biteStepTime = 0.045;

  final HorizontalDirection direction;
  double _fireTimer = 0.0;
  CaptainClownNose? _touchingPlayer;

  late final RectangleHitbox hitbox = RectangleHitbox(
    position: Vector2(9, 14),
    size: Vector2(32, 24),
    collisionType: CollisionType.passive,
  );

  $AssetsAudiosSfxTrapsSeashellGen get _sfx => Assets.audios.sfx.traps.seashell;

  @protected
  @override
  List<String> get sfxPool => _sfx.values;

  @override
  double get maxHealth => 3.0;

  @override
  double get contactDamage => _biteDamage;

  @override
  bool get isHazardActive =>
      !isPeacefulIdle &&
      current == _SeashellState.bite &&
      (animationTicker?.currentIndex == 3 || animationTicker?.currentIndex == 4);

  @override
  void enterIdleMode() {
    super.enterIdleMode();
    _fireTimer = 0.0;
    _touchingPlayer = null;
    if (current != _SeashellState.destroyed) current = _SeashellState.idle;
  }

  @override
  void onDamaged(double amount) {
    _fireTimer = 0.0;
    if (current == _SeashellState.hit) {
      animationTicker?.reset();
    } else {
      current = _SeashellState.hit;
    }
    playSfx(_sfx.hit);
  }

  @override
  void onDeath() {
    _fireTimer = 0.0;
    hitbox.collisionType = CollisionType.inactive;
    current = _SeashellState.destroyed;
    playSfx(_sfx.destroyed);
  }

  @override
  void onLoad() {
    super.onLoad();

    _loadAnimations();
    _configAnimationTickers();
    add(hitbox);

    if (direction.isRight) flipHorizontally();
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isPeacefulIdle) return;

    if (current == _SeashellState.destroyed ||
        current == _SeashellState.hit ||
        current == _SeashellState.bite ||
        current == _SeashellState.closing ||
        current == _SeashellState.fire) {
      return;
    }

    if (!isWithinActiveArea) return;

    final bool playerInMeleeRange = _isPlayerInMeleeRange();

    if (current == _SeashellState.opening) {
      if (!playerInMeleeRange) {
        _fireTimer = 0.0;
        current = _SeashellState.closing;
        playSfx(_sfx.closing);
      }
      return;
    }

    if (current == _SeashellState.idle) {
      if (playerInMeleeRange) {
        _fireTimer = 0.0;
        current = _SeashellState.opening;
        playSfx(_sfx.opening);
        return;
      }

      _fireTimer += dt;
      if (_fireTimer >= _fireInterval) {
        _fireTimer = 0.0;
        current = _SeashellState.fire;
      }
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    if (isPeacefulIdle) return;

    if (other is CaptainClownNose) {
      _touchingPlayer = other;
      final bool isOpenReady = (animationTicker?.currentIndex ?? 0) >= 2;
      if (current == _SeashellState.opening && isOpenReady && !other.isDead) {
        current = _SeashellState.bite;
      }
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);

    if (other == _touchingPlayer) _touchingPlayer = null;
  }

  bool _isPlayerInMeleeRange() {
    final LevelWorld? world = parent is LevelWorld ? parent as LevelWorld : findParent<LevelWorld>();
    if (world == null) return false;

    final CaptainClownNose player = world.player;
    if (!player.isMounted || player.isDead) return false;

    final ui.Offset shellCenter = hitbox.isMounted ? hitbox.toAbsoluteRect().center : toAbsoluteRect().center;
    final ui.Offset playerCenter = player.hitbox.isMounted
        ? player.hitbox.toAbsoluteRect().center
        : player.toAbsoluteRect().center;

    return (shellCenter - playerCenter).distance <= _meleeRange;
  }

  void _recoverFromAction() {
    _fireTimer = 0.0;
    if (_isPlayerInMeleeRange()) {
      current = _SeashellState.opening;
      if (isWithinActiveArea) playSfx(_sfx.opening);
    } else {
      current = _SeashellState.idle;
    }
  }

  void _loadAnimations() {
    final $AssetsImagesSpritesheetsTrapsSeashellGen seashell = Assets.images.spritesheets.traps.seashell;

    ui.Image fromCache(AssetGenImage image) => game.images.fromCache(removeAssetPrefix(image.path));

    final SpriteAnimation openingAnimation = SpriteAnimation.fromFrameData(
      fromCache(seashell.opening),
      SpriteAnimationData.sequenced(amount: 5, stepTime: _openCloseStepTime, textureSize: size, loop: false),
    );

    animations = <_SeashellState, SpriteAnimation>{
      _SeashellState.bite: SpriteAnimation.fromFrameData(
        fromCache(seashell.bite),
        SpriteAnimationData.sequenced(amount: 6, stepTime: _biteStepTime, textureSize: size, loop: false),
      ),
      _SeashellState.closing: openingAnimation.reversed(),
      _SeashellState.destroyed: SpriteAnimation.fromFrameData(
        fromCache(seashell.destroyed),
        SpriteAnimationData.sequenced(amount: 1, stepTime: stepTime, textureSize: size, loop: false),
      ),
      _SeashellState.fire: SpriteAnimation.fromFrameData(
        fromCache(seashell.fire),
        SpriteAnimationData.sequenced(amount: 6, stepTime: stepTime, textureSize: size, loop: false),
      ),
      _SeashellState.hit: SpriteAnimation.fromFrameData(
        fromCache(seashell.hit),
        SpriteAnimationData.sequenced(amount: 4, stepTime: stepTime, textureSize: size, loop: false),
      ),
      _SeashellState.idle: SpriteAnimation.fromFrameData(
        fromCache(seashell.idle),
        SpriteAnimationData.sequenced(amount: 1, stepTime: stepTime, textureSize: size, loop: false),
      ),
      _SeashellState.opening: openingAnimation,
    };

    current = _SeashellState.idle;
  }

  void _configAnimationTickers() {
    animationTickers?[_SeashellState.fire]
      ?..onFrame = _onFireFrame
      ..onComplete = _recoverFromAction;

    animationTickers?[_SeashellState.bite]
      ?..onFrame = _onBiteFrame
      ..onComplete = _recoverFromAction;

    animationTickers?[_SeashellState.closing]?.onComplete = _recoverFromAction;
    animationTickers?[_SeashellState.hit]?.onComplete = _recoverFromAction;

    animationTickers?[_SeashellState.destroyed]?.onComplete = () {
      final Component? container = parent;
      if (container != null) {
        Debris.spawn(
          parent: container,
          images: game.images,
          imagePath: Assets.images.spritesheets.traps.seashell.destroyed.path,
          position: position - Vector2(0, size.y / 2),
          textureSize: size,
          lifetime: 0.5,
        );
      }
      removeFromParent();
    };
  }

  void _onBiteFrame(int index) {
    if (index != 3) return;

    if (isWithinActiveArea) playSfx(_sfx.bite);

    final CaptainClownNose? target = _touchingPlayer;
    if (target != null && target.isMounted && !target.isDead && !target.isInvulnerable) {
      target.hit(contactDamage, knockback: appliesKnockback, sourceX: toAbsoluteRect().center.dx);
    }
  }

  void _onFireFrame(int index) {
    if (index != 3) return;

    if (isWithinActiveArea) playSfx(_sfx.fire);

    final Vector2 spawnOffset = Vector2(direction.value * (size.x / 2 - 4), -12);
    parent?.add(_Pearl(direction: direction, position: position + spawnOffset));
  }
}

enum _PearlState {
  destroyed,
  idle;

  bool get isIdle => this == idle;
}

class _Pearl extends SpriteGroupComponent<_PearlState>
    with HasGameReference<TreasureHuntersGame>, RiverpodMixin, GameAudioMixin, CollisionCallbacks, ProjectileMixin {
  new({required this.direction, required super.position})
    : super(size: Vector2.all(16), anchor: Anchor.center, priority: 10);

  static const double _dmg = 15.0;
  static const double _flashDuration = 0.06;

  final HorizontalDirection direction;
  final CircleHitbox hitbox = CircleHitbox(radius: 5, anchor: Anchor.center, position: Vector2.all(8));

  @override
  double get gravity => 95.0;

  @override
  double get flatFlightDuration => 0.22;

  @override
  bool get isProjectileActive => current?.isIdle ?? false;

  @override
  void destroyProjectile() {
    if (!isProjectileActive) return;

    _destroy(spawnDebris: true);
  }

  @override
  void onLoad() {
    super.onLoad();

    _loadSprites();
    add(hitbox);
  }

  @override
  void update(double dt) {
    super.update(dt);

    updateProjectileMovement(dt, direction, checkBottom: true);
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    if (!isProjectileActive) return;

    final bool hitsTerrain = other is CollisionBlock && !other.isPlatform;
    final bool hitsPlayer = other is CaptainClownNose && !other.isInvulnerable && !other.isDead;
    if (!hitsTerrain && !hitsPlayer) return;

    if (hitsPlayer) other.hit(_dmg, knockback: true, sourceX: toAbsoluteRect().center.dx);

    _destroy(spawnDebris: hitsTerrain);
  }

  void _destroy({required bool spawnDebris}) {
    current = _PearlState.destroyed;
    hitbox.collisionType = CollisionType.inactive;

    final bool isNearCamera = game.camera.visibleWorldRect
        .inflate(Trap.defaultActivationMargin)
        .overlaps(toAbsoluteRect());
    if (spawnDebris && isNearCamera) playSfx(Assets.audios.sfx.traps.seashell.pearlBreak);

    add(
      TimerComponent(
        period: _flashDuration,
        removeOnFinish: true,
        onTick: () {
          final Component? container = parent;
          if (spawnDebris && container != null) {
            Debris.spawn(
              parent: container,
              images: game.images,
              imagePath: Assets.images.spritesheets.traps.seashell.pearl.destroyed.path,
              position: position,
              textureSize: size,
              lifetime: 0.5,
            );
          }
          removeFromParent();
        },
      ),
    );
  }

  void _loadSprites() {
    final $AssetsImagesSpritesheetsTrapsSeashellPearlGen pearl = Assets.images.spritesheets.traps.seashell.pearl;

    sprites = <_PearlState, Sprite>{
      _PearlState.destroyed: Sprite(
        game.images.fromCache(removeAssetPrefix(pearl.destroyed.path)),
        srcSize: size,
      ),
      _PearlState.idle: Sprite(
        game.images.fromCache(removeAssetPrefix(pearl.idle.path)),
        srcSize: size,
      ),
    };

    current = _PearlState.idle;
  }
}
