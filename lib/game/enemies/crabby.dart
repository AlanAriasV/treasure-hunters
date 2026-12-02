import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum _CrabbyState { idle, running, jumping, falling, ground, anticipation, attack, hit, deadHit, deadGround }

class Crabby extends SpriteAnimationGroupComponent<_CrabbyState>
    with
        HasGameReference<TreasureHuntersGame>,
        RiverpodMixin,
        GameAudioMixin,
        CollisionCallbacks,
        PhysicsMixin,
        JumpMixin,
        Enemy,
        DamageableMixin,
        HazardMixin {
  Crabby({required HorizontalDirection initialDirection, required super.position, this.patrolStart, this.patrolEnd})
    : _facing = initialDirection.isNone ? HorizontalDirection.right : initialDirection,
      super(size: Vector2(72, 32), anchor: Anchor.bottomCenter);

  factory Crabby.fromTiled(TiledObject object) {
    final String facingStr = object.properties.getValue<String>('facing') ?? HorizontalDirection.right.name;
    final HorizontalDirection direction = HorizontalDirection.fromString(facingStr);

    return Crabby(
      initialDirection: direction,
      position: Vector2(object.position.x + object.size.x / 2, object.position.y + object.size.y),
      patrolStart: object.properties.getValue<double>('patrolStart'),
      patrolEnd: object.properties.getValue<double>('patrolEnd'),
    );
  }

  static const double _patrolSpeed = 52.0;
  static const double _chaseSpeed = 72.0;
  static const double _knockbackSpeed = 110.0;
  static const double _knockbackHopVelocity = -115.0;
  static const double _jumpStrength = 0.88;
  static const double _detectionRange = 176.0;
  static const double _attackTriggerRange = 40.0;
  static const double _attackDamage = 22.0;
  static const double _attackCooldown = 1.1;
  static const double _jumpCooldown = 1.25;

  final double? patrolStart;
  final double? patrolEnd;

  late final RectangleHitbox hitbox = RectangleHitbox(
    position: Vector2(22, 10),
    size: Vector2(28, 19),
    collisionType: CollisionType.passive,
  );
  late final AttackHitbox _attackHitbox = AttackHitbox(onHit: _onAttackHit);

  SpriteAnimationComponent? _attackEffect;
  HorizontalDirection _facing;
  double _currentSpeed = _patrolSpeed;
  double _knockbackDirection = 0.0;
  double _attackCooldownTimer = 0.0;
  double _jumpCooldownTimer = 0.0;
  bool _deadHitFinished = false;
  bool _vanishScheduled = false;
  bool _isChasing = false;

  $AssetsAudiosSfxEnemiesCrabbyGen get _sfx => Assets.audios.sfx.enemies.crabby;

  @protected
  @override
  List<String> get sfxPool => <String>[
    ..._sfx.values,
    Assets.audios.sfx.enemies.jump,
    Assets.audios.sfx.enemies.vanish,
  ];

  @override
  int get maxJumps => 1;

  @override
  double get movementSpeed => _currentSpeed;

  @override
  double get maxHealth => 3.0;

  @override
  double get contactDamage => 10.0;

  @override
  bool get isHazardActive => !isDead && !isPeacefulIdle && current != _CrabbyState.hit;

  @override
  void enterIdleMode() {
    super.enterIdleMode();
    if (isDead) return;

    _cancelAttack();
    _knockbackDirection = 0.0;
    velocity.x = 0.0;
    current = _CrabbyState.idle;
  }

  bool get _isLockedInCombat =>
      current == _CrabbyState.anticipation || current == _CrabbyState.attack || current == _CrabbyState.hit;

  @override
  void onLoad() {
    super.onLoad();

    _loadAnimations();
    _setupAnimationCallbacks();
    add(hitbox);
    add(_attackHitbox);

    current = _CrabbyState.idle;
    _syncFacing();
  }

  @override
  void onDamaged(double amount) {
    _cancelAttack();
    _attackCooldownTimer = 0.35;
    _applyKnockback();

    if (current == _CrabbyState.hit) {
      animationTicker?.reset();
    } else {
      current = _CrabbyState.hit;
    }
    playSfx(_sfx.hit);
  }

  @override
  void onDeath() {
    _cancelAttack();
    _deadHitFinished = false;
    hitbox.collisionType = CollisionType.inactive;
    _applyKnockback();
    current = _CrabbyState.deadHit;
    playSfx(_sfx.death);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isDead) {
      _updateDead(dt);
      return;
    }

    if (isPeacefulIdle) {
      if (!isOnGround) {
        updatePhysics(dt: dt, horizontalMovement: 0.0, hitbox: hitbox);
      } else {
        velocity.setZero();
      }
      if (current != _CrabbyState.idle) current = _CrabbyState.idle;
      return;
    }

    if (_attackCooldownTimer > 0.0) _attackCooldownTimer = (_attackCooldownTimer - dt).clamp(0.0, _attackCooldown);
    if (_jumpCooldownTimer > 0.0) _jumpCooldownTimer = (_jumpCooldownTimer - dt).clamp(0.0, _jumpCooldown);

    if (current == _CrabbyState.hit) {
      _updateKnockback(dt);
      return;
    }

    if (!isWithinActiveArea && isOnGround && current != _CrabbyState.anticipation && current != _CrabbyState.attack) {
      velocity.x = 0.0;
      if (current != _CrabbyState.idle) current = _CrabbyState.idle;
      return;
    }

    final bool wasOnGround = isOnGround;
    final double horizontalMovement = _computeHorizontalMovement();

    updatePhysics(dt: dt, horizontalMovement: horizontalMovement, hitbox: hitbox);

    final bool justLanded = !wasOnGround && isOnGround;
    _updateAnimationState(justLanded: justLanded);
    _syncFacing();
  }

  double _computeHorizontalMovement() {
    if (current == _CrabbyState.anticipation || current == _CrabbyState.attack) return 0.0;

    final Rect bodyRect = hitbox.isMounted ? hitbox.toAbsoluteRect() : toAbsoluteRect();

    if (!isOnGround) {
      if (hitWall) return 0.0;
      _currentSpeed = _isChasing ? _chaseSpeed : _patrolSpeed;
      return _facing.value.toDouble();
    }

    final CaptainClownNose? player = findPlayer();
    final bool seesPlayer =
        player != null &&
        canDetectPlayer(bodyRect: bodyRect, player: player, horizontalRange: _detectionRange, verticalTolerance: 48.0);

    if (seesPlayer) {
      _isChasing = true;
      return _decideChaseMovement(bodyRect: bodyRect, player: player);
    }

    _isChasing = false;
    return _decidePatrolMovement(bodyRect: bodyRect);
  }

  double _decideChaseMovement({required Rect bodyRect, required CaptainClownNose player}) {
    final Rect playerRect = player.hitbox.isMounted ? player.hitbox.toAbsoluteRect() : player.toAbsoluteRect();
    final double dx = playerRect.center.dx - bodyRect.center.dx;
    final double dy = (playerRect.center.dy - bodyRect.center.dy).abs();

    if (dx.abs() > 6.0) {
      _facing = dx < 0 ? HorizontalDirection.left : HorizontalDirection.right;
    }

    if (_attackCooldownTimer <= 0.0 && dx.abs() <= _attackTriggerRange && dy <= 28.0) {
      current = _CrabbyState.anticipation;
      if (isWithinActiveArea) playSfx(_sfx.anticipation);
      return 0.0;
    }

    if (_isAtPatrolBoundary(bodyRect: bodyRect, direction: _facing)) return 0.0;
    if (hitWall) return 0.0;

    if (!hasGroundAhead(bodyRect: bodyRect, direction: _facing)) {
      if (_jumpCooldownTimer <= 0.0 &&
          _canJumpAcrossGapInsideBounds(bodyRect: bodyRect, direction: _facing) &&
          jump(strength: _jumpStrength)) {
        if (isWithinActiveArea) playSfx(Assets.audios.sfx.enemies.jump);
        _jumpCooldownTimer = _jumpCooldown;
        _currentSpeed = _chaseSpeed;
        return _facing.value.toDouble();
      }
      return 0.0;
    }

    if (dx.abs() <= 6.0) return 0.0;

    _currentSpeed = _chaseSpeed;
    return _facing.value.toDouble();
  }

  double _decidePatrolMovement({required Rect bodyRect}) {
    if (hitWall || _isAtPatrolBoundary(bodyRect: bodyRect, direction: _facing)) {
      _reverseDirection();
      return 0.0;
    }

    if (!hasGroundAhead(bodyRect: bodyRect, direction: _facing)) {
      if (_jumpCooldownTimer <= 0.0 &&
          _canJumpAcrossGapInsideBounds(bodyRect: bodyRect, direction: _facing) &&
          jump(strength: _jumpStrength)) {
        if (isWithinActiveArea) playSfx(Assets.audios.sfx.enemies.jump);
        _jumpCooldownTimer = _jumpCooldown;
        _currentSpeed = _patrolSpeed;
        return _facing.value.toDouble();
      }

      _reverseDirection();
      return 0.0;
    }

    _currentSpeed = _patrolSpeed;
    return _facing.value.toDouble();
  }

  bool _isAtPatrolBoundary({required Rect bodyRect, required HorizontalDirection direction}) {
    if (direction.isLeft && patrolStart != null && bodyRect.left <= patrolStart!) return true;
    if (direction.isRight && patrolEnd != null && bodyRect.right >= patrolEnd!) return true;
    return false;
  }

  bool _canJumpAcrossGapInsideBounds({required Rect bodyRect, required HorizontalDirection direction}) {
    final double maxGapWidth = _isChasing ? 56.0 : 42.0;
    if (!canJumpSameLevelGap(bodyRect: bodyRect, direction: direction, maxGapWidth: maxGapWidth)) return false;

    if (direction.isLeft && patrolStart != null && bodyRect.left - 32.0 < patrolStart!) return false;
    if (direction.isRight && patrolEnd != null && bodyRect.right + 32.0 > patrolEnd!) return false;

    return true;
  }

  void _reverseDirection() {
    _facing = _facing.isLeft ? HorizontalDirection.right : HorizontalDirection.left;
  }

  void _syncFacing() {
    if (_facing.isRight && !isFlippedHorizontally) {
      flipHorizontallyAroundCenter();
    } else if (_facing.isLeft && isFlippedHorizontally) {
      flipHorizontallyAroundCenter();
    }
  }

  void _applyKnockback() {
    final CaptainClownNose? player = findPlayer();
    final double myCenterX = hitbox.isMounted ? hitbox.toAbsoluteRect().center.dx : position.x;

    if (player != null) {
      final double playerCenterX = player.hitbox.isMounted
          ? player.hitbox.toAbsoluteRect().center.dx
          : player.position.x;
      _knockbackDirection = myCenterX < playerCenterX ? -1.0 : 1.0;
    } else {
      _knockbackDirection = _facing.isRight ? -1.0 : 1.0;
    }

    velocity.setValues(_knockbackDirection * _knockbackSpeed, _knockbackHopVelocity);
    isOnGround = false;
    isOnPlatform = false;
  }

  void _updateKnockback(double dt) {
    _currentSpeed = _knockbackSpeed;
    final double horizontalMovement = _knockbackDirection;
    updatePhysics(dt: dt, horizontalMovement: horizontalMovement, hitbox: hitbox);
    if (isOnGround) _knockbackDirection = 0.0;
  }

  void _updateDead(double dt) {
    if (current != _CrabbyState.deadHit) return;

    _currentSpeed = _knockbackSpeed;
    updatePhysics(dt: dt, horizontalMovement: _knockbackDirection, hitbox: hitbox);
    if (isOnGround) {
      _knockbackDirection = 0.0;
      if (_deadHitFinished) current = _CrabbyState.deadGround;
    }
  }

  void _updateAnimationState({required bool justLanded}) {
    if (_isLockedInCombat) return;

    if (!isOnGround) {
      current = velocity.y < 0 ? _CrabbyState.jumping : _CrabbyState.falling;
      return;
    }

    if (justLanded) {
      current = velocity.x.abs() > 0 ? _CrabbyState.running : _CrabbyState.ground;
      return;
    }

    if (current == _CrabbyState.ground && velocity.x == 0) return;

    current = velocity.x.abs() > 0 ? _CrabbyState.running : _CrabbyState.idle;
  }

  void _loadAnimations() {
    final $AssetsImagesSpritesheetsTheCrustyCrewCrabbyGen crabby = Assets.images.spritesheets.theCrustyCrew.crabby;

    SpriteAnimation anim(AssetGenImage image, int amount, {double stepTime = stepTime, bool loop = true}) =>
        SpriteAnimation.fromFrameData(
          game.images.fromCache(removeAssetPrefix(image.path)),
          SpriteAnimationData.sequenced(amount: amount, stepTime: stepTime, textureSize: size, loop: loop),
        );

    animations = <_CrabbyState, SpriteAnimation>{
      _CrabbyState.idle: anim(crabby.idle, 9),
      _CrabbyState.running: anim(crabby.run, 6, stepTime: 0.08),
      _CrabbyState.jumping: anim(crabby.jump, 3, loop: false),
      _CrabbyState.falling: anim(crabby.fall, 1, loop: false),
      _CrabbyState.ground: anim(crabby.ground, 2, stepTime: 0.08, loop: false),
      _CrabbyState.anticipation: anim(crabby.anticipation, 3, stepTime: 0.08, loop: false),
      _CrabbyState.attack: anim(crabby.attack, 4, stepTime: 0.075, loop: false),
      _CrabbyState.hit: anim(crabby.hit, 4, stepTime: 0.08, loop: false),
      _CrabbyState.deadHit: anim(crabby.deadHit, 4, stepTime: 0.08, loop: false),
      _CrabbyState.deadGround: anim(crabby.deadGround, 4, stepTime: 0.09, loop: false),
    };
  }

  void _setupAnimationCallbacks() {
    animationTickers?[_CrabbyState.ground]?.onComplete = () {
      if (isOnGround && velocity.x == 0 && !isDead) current = _CrabbyState.idle;
    };

    animationTickers?[_CrabbyState.anticipation]?.onComplete = () {
      if (!isDead && current == _CrabbyState.anticipation) current = _CrabbyState.attack;
    };

    animationTickers?[_CrabbyState.attack]
      ?..onFrame = (int index) {
        if (index == 0) {
          _attackHitbox.activateMany(<HitboxRect>[
            (position: Vector2(-18, 8), size: Vector2(40, 20)),
            (position: Vector2(50, 8), size: Vector2(40, 20)),
          ]);
          _spawnAttackEffect();
          if (isWithinActiveArea) playSfx(_sfx.attack);
        } else if (index == 2) {
          _attackHitbox.deactivate();
        }
      }
      ..onComplete = () {
        _attackHitbox.deactivate();
        _attackCooldownTimer = _attackCooldown;
        if (!isDead && current == _CrabbyState.attack) current = _CrabbyState.idle;
      };

    animationTickers?[_CrabbyState.hit]?.onComplete = () {
      _knockbackDirection = 0.0;
      if (!isDead && current == _CrabbyState.hit) current = _CrabbyState.idle;
    };

    animationTickers?[_CrabbyState.deadHit]?.onComplete = () {
      _deadHitFinished = true;
    };

    animationTickers?[_CrabbyState.deadGround]?.onComplete = () {
      if (_vanishScheduled) return;
      _vanishScheduled = true;

      add(
        TimerComponent(
          period: 0.2,
          removeOnFinish: true,
          onTick: () {
            final Sprite? lastSprite = animations?[_CrabbyState.deadGround]?.frames.last.sprite;
            if (lastSprite == null) {
              removeFromParent();
              return;
            }
            vanishAndRemove(lastFrameSprite: lastSprite, localPivot: Vector2(37, 19));
          },
        ),
      );
    };
  }

  void _spawnAttackEffect() {
    _clearAttackEffect();

    final Image image = game.images.fromCache(
      removeAssetPrefix(Assets.images.spritesheets.theCrustyCrew.crabby.effects.attack.path),
    );
    final Vector2 effectSize = Vector2(118, 24);

    final SpriteAnimationComponent effect = SpriteAnimationComponent(
      animation: SpriteAnimation.fromFrameData(
        image,
        SpriteAnimationData.sequenced(amount: 3, stepTime: 0.06, textureSize: effectSize, loop: false),
      ),
      anchor: Anchor.center,
      position: Vector2(size.x / 2, 16),
      size: effectSize,
      removeOnFinish: true,
    );

    _attackEffect = effect;
    add(effect);
  }

  void _clearAttackEffect() {
    _attackEffect?.removeFromParent();
    _attackEffect = null;
  }

  void _cancelAttack() {
    _attackHitbox.deactivate();
    _clearAttackEffect();
  }

  void _onAttackHit(PositionComponent target) {
    if (target is CaptainClownNose && !target.isDead && !target.isInvulnerable) {
      final double sourceX = hitbox.isMounted ? hitbox.toAbsoluteRect().center.dx : position.x;
      target.hit(_attackDamage, knockback: true, sourceX: sourceX);
    }
  }
}
