import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

typedef _TotemPaths = ({String attack, String destroyed, String hit, String idle});

enum TotemVariant { top, bottom }

enum TotemState { idle, attack, hit, destroyed }

enum TotemColor {
  blue(60, bottomHeight: 23, hitboxX: 16, hitboxHeight: 21),
  green(30, bottomHeight: 22, hitboxX: 8, hitboxHeight: 22),
  red(24, bottomHeight: 22, hitboxX: 2, hitboxHeight: 22);

  const new(this.frameWidth, {required this.bottomHeight, required this.hitboxX, required this.hitboxHeight});

  static const double hitboxWidth = 20;

  final double frameWidth;
  final double bottomHeight;
  final double hitboxX;
  final double hitboxHeight;

  bool get isBlue => this == blue;
  bool get isGreen => this == green;
  bool get isRed => this == red;

  /// Horizontal offset of the wood hitbox center relative to the sprite center (when facing left).
  double get woodCenterOffsetX => (hitboxX + hitboxWidth / 2) - frameWidth / 2;

  Vector2 textureSizeFor(TotemVariant variant) => Vector2(frameWidth, variant == TotemVariant.top ? 32 : bottomHeight);

  static TotemColor fromString(String val) => values.firstWhere(
    (TotemColor tc) => tc.name == val,
    orElse: () => throw 'The value "$val" is not allowed, must be "blue", "green" or "red"',
  );

  _TotemPaths _pathsFor(TotemVariant variant) {
    final $AssetsImagesSpritesheetsTrapsTotemGen totem = Assets.images.spritesheets.traps.totem;

    return switch ((this, variant)) {
      (TotemColor.blue, TotemVariant.top) => (
        attack: totem.blue.top.attack.path,
        destroyed: totem.blue.top.destroyed.path,
        hit: totem.blue.top.hit.path,
        idle: totem.blue.top.idle.path,
      ),
      (TotemColor.blue, TotemVariant.bottom) => (
        attack: totem.blue.bottom.attack.path,
        destroyed: totem.blue.bottom.destroyed.path,
        hit: totem.blue.bottom.hit.path,
        idle: totem.blue.bottom.idle.path,
      ),
      (TotemColor.green, TotemVariant.top) => (
        attack: totem.green.top.attack.path,
        destroyed: totem.green.top.destroyed.path,
        hit: totem.green.top.hit.path,
        idle: totem.green.top.idle.path,
      ),
      (TotemColor.green, TotemVariant.bottom) => (
        attack: totem.green.bottom.attack.path,
        destroyed: totem.green.bottom.destroyed.path,
        hit: totem.green.bottom.hit.path,
        idle: totem.green.bottom.idle.path,
      ),
      (TotemColor.red, TotemVariant.top) => (
        attack: totem.red.top.attack.path,
        destroyed: totem.red.top.destroyed.path,
        hit: totem.red.top.hit.path,
        idle: totem.red.top.idle.path,
      ),
      (TotemColor.red, TotemVariant.bottom) => (
        attack: totem.red.bottom.attack.path,
        destroyed: totem.red.bottom.destroyed.path,
        hit: totem.red.bottom.hit.path,
        idle: totem.red.bottom.idle.path,
      ),
    };
  }
}

class Totem extends PositionComponent with HasGameReference<TreasureHuntersGame>, RiverpodMixin, GameAudioMixin, Trap {
  new({required this.heads, required super.position, this.facing = HorizontalDirection.left})
    : assert(heads.isNotEmpty, 'Totem must have at least one head'),
      super(anchor: Anchor.bottomCenter);

  factory Totem.fromTiled(TiledObject object) {
    final String headsStr = object.properties.getValue<String>('heads')!;
    final List<TotemColor> heads = headsStr
        .split(',')
        .map((String s) => s.trim().toLowerCase())
        .where((String s) => s.isNotEmpty)
        .map(TotemColor.fromString)
        .toList();

    final String facingStr = object.properties.getValue<String>('facing') ?? HorizontalDirection.left.name;

    return Totem(
      heads: heads,
      facing: HorizontalDirection.fromString(facingStr),
      position: Vector2(object.position.x + object.size.x / 2, object.position.y + object.size.y),
    );
  }

  static const double _minSpikeDistance = 150.0;
  static const double _minCooldown = 0.85;
  static const double _maxCooldown = 1.6;

  /// Colors ordered from top (index 0, rendered with `TotemVariant.top`) to bottom.
  final List<TotemColor> heads;
  final HorizontalDirection facing;

  final Random _random = Random();
  final List<_WoodSpike> _ownSpikes = <_WoodSpike>[];
  final Set<_TotemHead> _usedInCycle = <_TotemHead>{};
  _TotemHead? _lastAttacker;
  double _cooldown = 0.6;
  bool _hasMountedAnyHead = false;

  @protected
  @override
  List<String> get sfxPool => Assets.audios.sfx.traps.totem.values;

  @override
  void onLoad() {
    super.onLoad();

    _spawnHeads();
  }

  @override
  void enterIdleMode() {
    super.enterIdleMode();
    for (final _TotemHead head in children.whereType<_TotemHead>()) {
      head.enterIdleMode();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isPeacefulIdle) return;

    final List<_TotemHead> mountedHeads = children.whereType<_TotemHead>().toList();
    if (mountedHeads.isEmpty) {
      if (_hasMountedAnyHead) removeFromParent();
      return;
    }
    _hasMountedAnyHead = true;

    _ownSpikes.removeWhere((_WoodSpike s) => s.isRemoved || !(s.current?.isIdle ?? false));

    final Rect activeArea = activeWorldArea;
    final List<_TotemHead> activeHeads = mountedHeads
        .where((_TotemHead h) => h.isMounted && h.current != TotemState.destroyed && activeArea.overlaps(h.toAbsoluteRect()))
        .toList();

    if (activeHeads.isEmpty) return;

    // Solo puede atacar una cabeza de esta torre a la vez.
    if (activeHeads.any((_TotemHead h) => h.current == TotemState.attack)) return;

    _cooldown -= dt.clamp(0.0, 1 / 30);
    if (_cooldown > 0) return;

    final List<_TotemHead> eligible = activeHeads
        .where((_TotemHead h) => h.current == TotemState.idle && !_hasNearbyOwnSpike(h))
        .toList();

    if (eligible.isEmpty) return;

    _usedInCycle.removeWhere((_TotemHead h) => !h.isMounted || h.current == TotemState.destroyed);

    // Bolsa aleatoria (shuffle bag): todas las cabezas de esta torre disparan una vez antes de repetir.
    List<_TotemHead> pool = eligible.where((_TotemHead h) => !_usedInCycle.contains(h)).toList();
    if (pool.isEmpty) {
      _usedInCycle.clear();
      pool = eligible.length > 1 ? eligible.where((_TotemHead h) => h != _lastAttacker).toList() : eligible;
    }

    final _TotemHead chosen = pool[_random.nextInt(pool.length)];
    _lastAttacker = chosen;
    _usedInCycle.add(chosen);
    chosen.attack();

    _cooldown = _minCooldown + _random.nextDouble() * (_maxCooldown - _minCooldown);
  }

  void _spawnHeads() {
    double currentBottomY = 0.0;

    for (int i = heads.length - 1; i >= 0; i--) {
      final TotemColor color = heads[i];
      final TotemVariant variant = i == 0 ? TotemVariant.top : TotemVariant.bottom;
      final Vector2 headSize = color.textureSizeFor(variant);

      final double woodOffsetX = color.woodCenterOffsetX * (facing.isRight ? -1 : 1);
      final double hitboxBottomFromCenter = (headSize.y - 22 + color.hitboxHeight) - headSize.y / 2;
      final double headY = currentBottomY - hitboxBottomFromCenter;

      add(_TotemHead(color: color, variant: variant, facing: facing, position: Vector2(-woodOffsetX, headY)));

      currentBottomY -= color.hitboxHeight;
    }
  }

  void _registerSpike(_WoodSpike spike) {
    final Component? world = parent;
    if (world == null) return;

    _ownSpikes.add(spike);
    world.add(spike);
  }

  bool _hasNearbyOwnSpike(_TotemHead head) {
    final Vector2 headPos = head.absolutePosition;
    for (final _WoodSpike spike in _ownSpikes) {
      if (!spike.isMounted) continue;
      if (headPos.distanceTo(spike.position) < _minSpikeDistance) return true;
    }
    return false;
  }
}

class _TotemHead extends SpriteAnimationGroupComponent<TotemState>
    with HasGameReference<TreasureHuntersGame>, RiverpodMixin, GameAudioMixin, DamageableMixin, HazardMixin {
  new({required this.color, required this.variant, required this.facing, required super.position})
    : super(size: color.textureSizeFor(variant), anchor: Anchor.center);

  final TotemColor color;
  final TotemVariant variant;
  final HorizontalDirection facing;
  late final RectangleHitbox hitbox;

  $AssetsAudiosSfxTrapsTotemGen get _sfx => Assets.audios.sfx.traps.totem;

  @protected
  @override
  Iterable<String> get sfxPool => _sfx.values;

  @override
  double get maxHealth => 2.0;

  bool _isPeacefulIdle = false;

  @override
  bool get isHazardActive => !_isPeacefulIdle && current != TotemState.destroyed;

  void enterIdleMode() {
    _isPeacefulIdle = true;
    if (current != TotemState.destroyed) current = TotemState.idle;
  }

  double _velocityY = 0.0;

  @override
  void onLoad() {
    super.onLoad();

    _loadAnimations();
    _createHitbox();

    if (facing.isRight) flipHorizontallyAroundCenter();
  }

  @override
  void update(double dt) {
    super.update(dt);

    _updateGravity(dt);
  }

  void attack() {
    if (current != TotemState.idle) return;

    current = TotemState.attack;
  }

  @override
  void onDamaged(double amount) {
    current = TotemState.hit;
    playSfx(_sfx.hit);
  }

  @override
  void onDeath() => destroy();

  void destroy() {
    if (current == TotemState.destroyed) return;

    hitbox.collisionType = CollisionType.inactive;
    current = TotemState.destroyed;
    playSfx(_sfx.destroyed);
  }

  void _loadAnimations() {
    final _TotemPaths paths = color._pathsFor(variant);
    final Vector2 textureSize = color.textureSizeFor(variant);

    SpriteAnimation createAnimation(String path, int amount, {bool loop = false}) => SpriteAnimation.fromFrameData(
      game.images.fromCache(removeAssetPrefix(path)),
      SpriteAnimationData.sequenced(amount: amount, stepTime: stepTime, textureSize: textureSize, loop: loop),
    );

    animations = <TotemState, SpriteAnimation>{
      TotemState.attack: createAnimation(paths.attack, 6),
      TotemState.destroyed: createAnimation(paths.destroyed, 1),
      TotemState.hit: createAnimation(paths.hit, 4),
      TotemState.idle: createAnimation(paths.idle, 1, loop: true),
    };

    animationTickers?[TotemState.attack]
      ?..onFrame = (int index) {
        if (index == 3) _fireWoodSpike();
      }
      ..onComplete = () {
        if (current == TotemState.attack) current = TotemState.idle;
      };

    animationTickers?[TotemState.hit]?.onComplete = () {
      if (current == TotemState.hit) current = TotemState.idle;
    };

    animationTickers?[TotemState.destroyed]?.onComplete = () {
      _spawnDebris(paths.destroyed);
      removeFromParent();
    };

    current = TotemState.idle;
  }

  void _fireWoodSpike() {
    if (!hitbox.isMounted) return;

    final Rect rect = hitbox.toAbsoluteRect();
    final double spawnX = facing.isRight ? rect.right + 4 : rect.left - 4;
    final double spawnY = rect.bottom - 6;

    playSfx(_sfx.attack);

    final _WoodSpike spike = _WoodSpike(direction: facing, position: Vector2(spawnX, spawnY));
    final Component? tower = parent;
    if (tower is Totem) {
      tower._registerSpike(spike);
    } else {
      findParent<LevelWorld>()?.add(spike);
    }
  }

  void _createHitbox() {
    hitbox = RectangleHitbox(
      collisionType: CollisionType.passive,
      anchor: Anchor.topLeft,
      position: Vector2(color.hitboxX, size.y - 22),
      size: Vector2(TotemColor.hitboxWidth, color.hitboxHeight),
    );
    add(hitbox);
  }

  void _updateGravity(double dt) {
    if (current == TotemState.destroyed || !hitbox.isMounted) return;

    final double clampedDt = dt.clamp(0.0, 1 / 30);
    final Rect previousRect = hitbox.toAbsoluteRect();

    _velocityY += gravity * clampedDt;
    if (_velocityY > terminalVelocity) _velocityY = terminalVelocity;
    position.y += _velocityY * clampedDt;

    final Rect bodyRect = hitbox.toAbsoluteRect();
    double? landingTop;
    double landingVelocityY = 0.0;

    void considerSupport(Rect supportRect, {double supportVelocityY = 0.0}) {
      final bool overlapsX = bodyRect.left < supportRect.right && bodyRect.right > supportRect.left;
      if (!overlapsX) return;

      final bool crossedTop = previousRect.bottom <= supportRect.top + 4 && bodyRect.bottom >= supportRect.top;
      if (crossedTop) {
        if (landingTop == null || supportRect.top < landingTop!) {
          landingTop = supportRect.top;
          landingVelocityY = supportVelocityY;
        }
      }
    }

    final LevelWorld? world = findParent<LevelWorld>();
    if (world != null) {
      for (final CollisionBlock block in world.collisionBlocks) {
        considerSupport(block.toAbsoluteRect());
      }
    }

    final Component? tower = parent;
    if (tower != null) {
      for (final _TotemHead other in tower.children.whereType<_TotemHead>()) {
        if (other == this || other.current == TotemState.destroyed || !other.hitbox.isMounted) continue;
        considerSupport(other.hitbox.toAbsoluteRect(), supportVelocityY: other._velocityY);
      }
    }

    if (landingTop != null) {
      position.y -= bodyRect.bottom - landingTop!;
      _velocityY = landingVelocityY;
    }
  }

  void _spawnDebris(String destroyedPath) {
    final Component? world = findParent<LevelWorld>() ?? parent;
    if (world == null) return;

    Debris.spawn(
      parent: world,
      images: game.images,
      imagePath: destroyedPath,
      position: absolutePosition,
      textureSize: color.textureSizeFor(variant),
    );
  }
}

enum _WoodSpikeState {
  idle,
  destroyed;

  bool get isIdle => this == idle;
  bool get isDestroyed => this == destroyed;
}

class _WoodSpike extends SpriteGroupComponent<_WoodSpikeState>
    with HasGameReference<TreasureHuntersGame>, RiverpodMixin, GameAudioMixin, CollisionCallbacks, ProjectileMixin {
  new({required this.direction, required super.position}) : super(size: Vector2(16, 16), anchor: Anchor.center);

  final HorizontalDirection direction;
  final RectangleHitbox hitbox = RectangleHitbox(anchor: Anchor.center, position: Vector2.all(8), size: Vector2(10, 6));

  static const double _dmg = 10.0;
  static const double _flashDuration = 0.06;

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

    if (direction.isRight) flipHorizontallyAroundCenter();
  }

  @override
  void update(double dt) {
    super.update(dt);

    updateProjectileMovement(dt, direction);
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    if (!current!.isIdle) return;

    final bool hitsWall = other is CollisionBlock && !other.isPlatform;
    final bool hitsPlayer = other is CaptainClownNose && !other.isInvulnerable && !other.isDead;
    if (!hitsWall && !hitsPlayer) return;

    if (hitsPlayer) other.hit(_dmg);

    _destroy(spawnDebris: hitsWall);
  }

  void _destroy({required bool spawnDebris}) {
    current = _WoodSpikeState.destroyed;
    hitbox.collisionType = CollisionType.inactive;
    final bool isNearCamera = game.camera.visibleWorldRect
        .inflate(Trap.defaultActivationMargin)
        .overlaps(toAbsoluteRect());
    if (spawnDebris && isNearCamera) playSfx(Assets.audios.sfx.traps.totem.spikeBreak);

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
              imagePath: Assets.images.spritesheets.traps.totem.woodSpike.destroyed.path,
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
    final $AssetsImagesSpritesheetsTrapsTotemWoodSpikeGen woodSpike = Assets.images.spritesheets.traps.totem.woodSpike;

    sprites = <_WoodSpikeState, Sprite>{
      _WoodSpikeState.destroyed: Sprite(
        game.images.fromCache(removeAssetPrefix(woodSpike.destroyed.path)),
        srcSize: Vector2.all(16),
      ),
      _WoodSpikeState.idle: Sprite(
        game.images.fromCache(removeAssetPrefix(woodSpike.idle.path)),
        srcSize: Vector2.all(16),
      ),
    };

    current = _WoodSpikeState.idle;
  }
}
