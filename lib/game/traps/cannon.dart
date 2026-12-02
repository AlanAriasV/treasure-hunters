import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum _CannonState { destroyed, fire, hit, idle }

class Cannon extends SpriteAnimationGroupComponent<_CannonState>
    with HasGameReference<TreasureHuntersGame>, Trap, DamageableMixin, HazardMixin, RiverpodMixin, GameAudioMixin {
  new({required this.direction, super.position}) : super(size: Vector2(40, 26));

  factory Cannon.fromTiled(TiledObject object) {
    final Vector2 position = object.position;
    final HorizontalDirection direction = HorizontalDirection.fromString(object.properties.getValue<String>('facing')!);

    return Cannon(direction: direction, position: position);
  }

  static const double _fireInterval = 5.0;

  final HorizontalDirection direction;
  double _fireTimer = 0.0;
  late final RectangleHitbox hitbox = RectangleHitbox(
    collisionType: CollisionType.passive,
    anchor: Anchor.center,
    position: size / 2,
    size: Vector2(30, 23),
  );

  $AssetsAudiosSfxTrapsCannonGen get _sfx => Assets.audios.sfx.traps.cannon;

  @protected
  @override
  List<String> get sfxPool => _sfx.values;

  @override
  double get maxHealth => 3;

  @override
  void onDeath() {
    current = _CannonState.destroyed;
    playSfx(_sfx.destroyed);
  }

  @override
  void onDamaged(double amount) {
    current = _CannonState.hit;
    playSfx(_sfx.hit);
  }

  @override
  bool get isHazardActive => !isPeacefulIdle && current != _CannonState.destroyed;

  @override
  void enterIdleMode() {
    super.enterIdleMode();
    _fireTimer = 0.0;
    if (current != _CannonState.destroyed) current = _CannonState.idle;
  }

  @override
  void onLoad() {
    super.onLoad();

    _loadAnimations();
    _configAnimationTickers();
    add(hitbox);

    if (direction.isRight) flipHorizontallyAroundCenter();
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isPeacefulIdle || current != _CannonState.idle || !isWithinActiveArea) return;
    _fireTimer += dt;

    if (_fireTimer >= _fireInterval) {
      _fireTimer = 0.0;
      current = _CannonState.fire;
    }
  }

  void _loadAnimations() {
    final $AssetsImagesSpritesheetsTrapsCannonGen cannon = Assets.images.spritesheets.traps.cannon;

    ui.Image fromCache(AssetGenImage image) => game.images.fromCache(removeAssetPrefix(image.path));

    animations = <_CannonState, SpriteAnimation>{
      _CannonState.destroyed: SpriteAnimation.fromFrameData(
        fromCache(cannon.destroyed),
        SpriteAnimationData.sequenced(amount: 1, stepTime: stepTime, textureSize: size, loop: false),
      ),
      _CannonState.fire: SpriteAnimation.fromFrameData(
        fromCache(cannon.fire),
        SpriteAnimationData.sequenced(amount: 6, stepTime: stepTime, textureSize: size, loop: false),
      ),
      _CannonState.hit: SpriteAnimation.fromFrameData(
        fromCache(cannon.hit),
        SpriteAnimationData.sequenced(amount: 4, stepTime: stepTime, textureSize: size, loop: false),
      ),
      _CannonState.idle: SpriteAnimation.fromFrameData(
        fromCache(cannon.idle),
        SpriteAnimationData.sequenced(amount: 1, stepTime: stepTime, textureSize: size, loop: false),
      ),
    };

    current = _CannonState.idle;
  }

  void _configAnimationTickers() {
    animationTickers?[_CannonState.fire]
      ?..onFrame = _onFireFrame
      ..onComplete = () => current = _CannonState.idle;
    animationTickers?[_CannonState.hit]?.onComplete = () => current = _CannonState.idle;
    animationTickers?[_CannonState.destroyed]?.onComplete = () {
      hitbox.collisionType = CollisionType.inactive;
      removeFromParent();

      final Component? container = parent;
      if (container != null) {
        final ui.Offset center = toAbsoluteRect().center;
        Debris.spawn(
          parent: container,
          images: game.images,
          imagePath: Assets.images.spritesheets.traps.cannon.destroyed.path,
          position: Vector2(center.dx, center.dy),
          textureSize: size,
          lifetime: 0.5,
        );
      }
    };
  }

  void _onFireFrame(int index) {
    if (index != 3) return;

    playSfx(_sfx.fire);
    final ui.Rect rect = toAbsoluteRect();
    final double spawnX = direction.isLeft ? rect.left + 4.0 : rect.right - 4.0;
    parent?.add(_CannonBall(direction: direction, position: Vector2(spawnX, rect.top + 11)));
  }
}

enum _CannonBallState {
  explosion,
  idle;

  bool get isExplosion => this == explosion;
  bool get isIdle => this == idle;
}

class _CannonBall extends SpriteAnimationGroupComponent<_CannonBallState>
    with
        HasGameReference<TreasureHuntersGame>,
        RiverpodMixin,
        GameAudioMixin,
        CollisionCallbacks,
        ProjectileMixin,
        HazardMixin {
  new({required this.direction, super.position}) : super(anchor: Anchor.center, priority: 10);

  final HorizontalDirection direction;
  final CircleHitbox hitbox = CircleHitbox();

  @override
  double get gravity => 95.0;

  @override
  double get flatFlightDuration => 0.22;

  @override
  double get contactDamage => 35.0;

  @override
  bool get isDestructible => false;

  @override
  bool get isProjectileActive => current?.isIdle ?? false;

  @override
  void onLoad() {
    super.onLoad();

    _loadSprite();
    _configAnimationTickers();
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

    if (current!.isExplosion) return;

    if (other is CollisionBlock && !other.isPlatform) _destroy(spawnDebris: true);
    if (other is CaptainClownNose) {
      other.hit(contactDamage, knockback: appliesKnockback, sourceX: toAbsoluteRect().center.dx);
      _destroy(spawnDebris: false);
    }
  }

  void _loadSprite() {
    final $AssetsImagesSpritesheetsTrapsCannonBallGen ball = Assets.images.spritesheets.traps.cannon.ball;

    ui.Image fromCache(AssetGenImage image) => game.images.fromCache(removeAssetPrefix(image.path));

    animations = <_CannonBallState, SpriteAnimation>{
      _CannonBallState.explosion: SpriteAnimation.fromFrameData(
        fromCache(ball.explosion),
        SpriteAnimationData.sequenced(amount: 7, stepTime: stepTime, textureSize: Vector2(54, 60), loop: false),
      ),
      _CannonBallState.idle: SpriteAnimation.fromFrameData(
        fromCache(ball.idle),
        SpriteAnimationData.sequenced(amount: 1, stepTime: stepTime, textureSize: Vector2.all(16), loop: false),
      ),
    };

    current = _CannonBallState.idle;
  }

  void _configAnimationTickers() {
    animationTickers?[_CannonBallState.explosion]?.onComplete = removeFromParent;
  }

  void _destroy({required bool spawnDebris}) {
    hitbox.collisionType = CollisionType.inactive;
    final bool isNearCamera = game.camera.visibleWorldRect
        .inflate(Trap.defaultActivationMargin)
        .overlaps(toAbsoluteRect());
    if (isNearCamera) playSfx(Assets.audios.sfx.traps.cannon.explosion);

    final Component? container = parent;

    if (spawnDebris && container != null) {
      current = _CannonBallState.explosion;
      anchor = const Anchor(0.465, 0.57);

      Debris.spawn(
        parent: container,
        images: game.images,
        imagePath: Assets.images.spritesheets.traps.cannon.ball.destroyed.path,
        position: position,
        textureSize: Vector2.all(16),
        lifetime: 0.5,
        startFrame: 0,
      );
    } else {
      removeFromParent();
    }
  }
}
