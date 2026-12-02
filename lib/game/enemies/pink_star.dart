import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum _PinkStarState { idle, running, jumping, falling, ground, anticipation, attack, hit, deadHit, deadGround }

class PinkStar extends SpriteAnimationGroupComponent<_PinkStarState>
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
  PinkStar({
    required HorizontalDirection initialDirection,
    required super.position,
    this.patrolStart,
    this.patrolEnd,
  }) : _facing = initialDirection.isNone ? HorizontalDirection.left : initialDirection,
       super(size: Vector2(34, 30), anchor: Anchor.bottomCenter);

  factory PinkStar.fromTiled(TiledObject object) {
    final String facingStr = object.properties.getValue<String>('facing') ?? HorizontalDirection.left.name;
    final HorizontalDirection direction = HorizontalDirection.fromString(facingStr);

    return PinkStar(
      initialDirection: direction,
      position: Vector2(object.position.x + object.size.x / 2, object.position.y + object.size.y),
      patrolStart: object.properties.getValue<double>('patrolStart'),
      patrolEnd: object.properties.getValue<double>('patrolEnd'),
    );
  }

  static const double _patrolSpeed = 50.0;
  static const double _chaseSpeed = 72.0;
  static const double _rollSpeed = 135.0;
  static const double _knockbackSpeed = 115.0;
  static const double _knockbackHopVelocity = -115.0;
  static const double _jumpStrength = 0.88;
  static const double _detectionRange = 180.0;
  static const double _attackTriggerRange = 112.0;
  static const double _attackDamage = 16.0;
  static const double _maxRollDuration = 0.85;
  static const double _attackCooldown = 1.4;
  static const double _jumpCooldown = 1.25;

  final double? patrolStart;
  final double? patrolEnd;

  late final RectangleHitbox hitbox = RectangleHitbox(
    position: Vector2(7, 7),
    size: Vector2(20, 22),
    collisionType: CollisionType.passive,
  );
  late final AttackHitbox _attackHitbox = AttackHitbox(onHit: _onAttackHit);

  SpriteAnimationComponent? _attackEffect;
  HorizontalDirection _facing;
  double _currentSpeed = _patrolSpeed;
  double _knockbackDirection = 0.0;
  double _rollTimer = 0.0;
  double _rollSfxTimer = 0.0;
  double _attackCooldownTimer = 0.0;
  double _jumpCooldownTimer = 0.0;
  bool _deadHitFinished = false;
  bool _vanishScheduled = false;
  bool _isChasing = false;

  $AssetsAudiosSfxEnemiesPinkStarGen get _sfx => Assets.audios.sfx.enemies.pinkStar;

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
  double get maxHealth => 2.0;

  @override
  double get contactDamage => 8.0;

  @override
  bool get isHazardActive => !isDead && !isPeacefulIdle && current != _PinkStarState.hit;

  @override
  void enterIdleMode() {
    super.enterIdleMode();
    if (isDead) return;

    _cancelAttack();
    _knockbackDirection = 0.0;
    velocity.x = 0.0;
    current = _PinkStarState.idle;
  }

  bool get _isLockedInCombat =>
      current == _PinkStarState.anticipation || current == _PinkStarState.attack || current == _PinkStarState.hit;

  @override
  void onLoad() {
    super.onLoad();

    _loadAnimations();
    _setupAnimationCallbacks();
    add(hitbox);
    add(_attackHitbox);

    current = _PinkStarState.idle;
    _syncFacing();
  }

  @override
  void onDamaged(double amount) {
    _cancelAttack();
    _attackCooldownTimer = 0.4;
    _applyKnockback();

    if (current == _PinkStarState.hit) {
      animationTicker?.reset();
    } else {
      current = _PinkStarState.hit;
    }
    playSfx(_sfx.hit);
  }

  @override
  void onDeath() {
    _cancelAttack();
    _deadHitFinished = false;
    _vanishScheduled = false;
    hitbox.collisionType = CollisionType.inactive;
    _applyKnockback();
    current = _PinkStarState.deadHit;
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
      if (current != _PinkStarState.idle) current = _PinkStarState.idle;
      return;
    }

    if (_attackCooldownTimer > 0.0) _attackCooldownTimer = (_attackCooldownTimer - dt).clamp(0.0, _attackCooldown);
    if (_jumpCooldownTimer > 0.0) _jumpCooldownTimer = (_jumpCooldownTimer - dt).clamp(0.0, _jumpCooldown);

    if (current == _PinkStarState.hit) {
      _updateKnockback(dt);
      return;
    }

    if (!isWithinActiveArea &&
        isOnGround &&
        current != _PinkStarState.anticipation &&
        current != _PinkStarState.attack) {
      velocity.x = 0.0;
      if (current != _PinkStarState.idle) current = _PinkStarState.idle;
      return;
    }

    final bool wasOnGround = isOnGround;
    final double horizontalMovement = _computeHorizontalMovement(dt);

    updatePhysics(dt: dt, horizontalMovement: horizontalMovement, hitbox: hitbox);

    if (current == _PinkStarState.attack &&
        (_rollTimer >= _maxRollDuration ||
            hitWall ||
            _isAtPatrolBoundary(
              bodyRect: hitbox.isMounted ? hitbox.toAbsoluteRect() : toAbsoluteRect(),
              direction: _facing,
            ) ||
            !hasGroundAhead(
              bodyRect: hitbox.isMounted ? hitbox.toAbsoluteRect() : toAbsoluteRect(),
              direction: _facing,
            ))) {
      _finishRoll();
    }

    final bool justLanded = !wasOnGround && isOnGround;
    _updateAnimationState(justLanded: justLanded);
    _syncFacing();
  }

  double _computeHorizontalMovement(double dt) {
    if (current == _PinkStarState.anticipation) return 0.0;

    final Rect bodyRect = hitbox.isMounted ? hitbox.toAbsoluteRect() : toAbsoluteRect();

    if (current == _PinkStarState.attack) {
      _rollTimer += dt;
      _rollSfxTimer += dt;
      if (_rollSfxTimer >= 0.36) {
        _rollSfxTimer -= 0.36;
        if (isWithinActiveArea) playSfx(_sfx.attack);
      }
      if (_rollTimer >= _maxRollDuration ||
          hitWall ||
          _isAtPatrolBoundary(bodyRect: bodyRect, direction: _facing) ||
          !hasGroundAhead(bodyRect: bodyRect, direction: _facing)) {
        return 0.0;
      }

      _currentSpeed = _rollSpeed;
      return _facing.value.toDouble();
    }

    if (!isOnGround) {
      if (hitWall) return 0.0;
      _currentSpeed = _isChasing ? _chaseSpeed : _patrolSpeed;
      return _facing.value.toDouble();
    }

    final CaptainClownNose? player = findPlayer();
    final bool seesPlayer =
        player != null &&
        canDetectPlayer(
          bodyRect: bodyRect,
          player: player,
          horizontalRange: _detectionRange,
          verticalTolerance: 48.0,
        );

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

    final bool canStartRoll =
        _attackCooldownTimer <= 0.0 &&
        dx.abs() <= _attackTriggerRange &&
        dy <= 28.0 &&
        !hitWall &&
        !_isAtPatrolBoundary(bodyRect: bodyRect, direction: _facing) &&
        hasGroundAhead(bodyRect: bodyRect, direction: _facing);

    if (canStartRoll) {
      current = _PinkStarState.anticipation;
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
    final double maxGapWidth = _isChasing ? 54.0 : 40.0;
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
      final double playerCenterX = player.hitbox.isMounted ? player.hitbox.toAbsoluteRect().center.dx : player.position.x;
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
    updatePhysics(dt: dt, horizontalMovement: _knockbackDirection, hitbox: hitbox);
    if (isOnGround) _knockbackDirection = 0.0;
  }

  void _updateDead(double dt) {
    if (current != _PinkStarState.deadHit) return;

    _currentSpeed = _knockbackSpeed;
    updatePhysics(dt: dt, horizontalMovement: _knockbackDirection, hitbox: hitbox);
    if (isOnGround) {
      _knockbackDirection = 0.0;
      if (_deadHitFinished) current = _PinkStarState.deadGround;
    }
  }

  void _updateAnimationState({required bool justLanded}) {
    if (_isLockedInCombat) return;

    if (!isOnGround) {
      current = velocity.y < 0 ? _PinkStarState.jumping : _PinkStarState.falling;
      return;
    }

    if (justLanded) {
      current = velocity.x.abs() > 0 ? _PinkStarState.running : _PinkStarState.ground;
      return;
    }

    if (current == _PinkStarState.ground && velocity.x == 0) return;

    current = velocity.x.abs() > 0 ? _PinkStarState.running : _PinkStarState.idle;
  }

  void _loadAnimations() {
    final $AssetsImagesSpritesheetsTheCrustyCrewPinkStarGen pinkStar = Assets.images.spritesheets.theCrustyCrew.pinkStar;

    SpriteAnimation anim(AssetGenImage image, int amount, {double stepTime = stepTime, bool loop = true}) =>
        SpriteAnimation.fromFrameData(
          game.images.fromCache(removeAssetPrefix(image.path)),
          SpriteAnimationData.sequenced(amount: amount, stepTime: stepTime, textureSize: size, loop: loop),
        );

    animations = <_PinkStarState, SpriteAnimation>{
      _PinkStarState.idle: anim(pinkStar.idle, 8),
      _PinkStarState.running: anim(pinkStar.run, 6, stepTime: 0.08),
      _PinkStarState.jumping: anim(pinkStar.jump, 3, loop: false),
      _PinkStarState.falling: anim(pinkStar.fall, 1, loop: false),
      _PinkStarState.ground: anim(pinkStar.ground, 2, stepTime: 0.08, loop: false),
      _PinkStarState.anticipation: anim(pinkStar.anticipation, 3, stepTime: 0.09, loop: false),
      _PinkStarState.attack: anim(pinkStar.attack, 4, stepTime: 0.065),
      _PinkStarState.hit: anim(pinkStar.hit, 4, stepTime: 0.08, loop: false),
      _PinkStarState.deadHit: anim(pinkStar.deadHit, 4, stepTime: 0.08, loop: false),
      _PinkStarState.deadGround: anim(pinkStar.deadGround, 4, stepTime: 0.09, loop: false),
    };
  }

  void _setupAnimationCallbacks() {
    animationTickers?[_PinkStarState.ground]?.onComplete = () {
      if (isOnGround && velocity.x == 0 && !isDead) current = _PinkStarState.idle;
    };

    animationTickers?[_PinkStarState.anticipation]?.onComplete = () {
      if (isDead || current != _PinkStarState.anticipation) return;

      _rollTimer = 0.0;
      _rollSfxTimer = 0.0;
      _attackHitbox.activate(position: Vector2(5, 6), size: Vector2(24, 22));
      _spawnAttackEffect();
      if (isWithinActiveArea) playSfx(_sfx.attack);
      current = _PinkStarState.attack;
    };

    animationTickers?[_PinkStarState.hit]?.onComplete = () {
      _knockbackDirection = 0.0;
      if (!isDead && current == _PinkStarState.hit) current = _PinkStarState.idle;
    };

    animationTickers?[_PinkStarState.deadHit]?.onComplete = () {
      _deadHitFinished = true;
    };

    animationTickers?[_PinkStarState.deadGround]?.onComplete = () {
      if (_vanishScheduled) return;
      _vanishScheduled = true;

      add(
        TimerComponent(
          period: 0.2,
          removeOnFinish: true,
          onTick: () {
            final Sprite? lastSprite = animations?[_PinkStarState.deadGround]?.frames.last.sprite;
            if (lastSprite == null) {
              removeFromParent();
              return;
            }
            vanishAndRemove(lastFrameSprite: lastSprite, localPivot: Vector2(20.5, 19.5));
          },
        ),
      );
    };
  }

  void _finishRoll() {
    _rollTimer = 0.0;
    _rollSfxTimer = 0.0;
    _attackHitbox.deactivate();
    _clearAttackEffect();
    _attackCooldownTimer = _attackCooldown;
    if (!isDead && current == _PinkStarState.attack) current = _PinkStarState.idle;
  }

  void _spawnAttackEffect() {
    _clearAttackEffect();

    final Image image = game.images.fromCache(
      removeAssetPrefix(Assets.images.spritesheets.theCrustyCrew.pinkStar.effects.attack.path),
    );
    final Vector2 effectSize = Vector2(16, 12);

    final SpriteAnimationComponent effect = SpriteAnimationComponent(
      animation: SpriteAnimation.fromFrameData(
        image,
        SpriteAnimationData.sequenced(amount: 4, stepTime: 0.07, textureSize: effectSize),
      ),
      anchor: Anchor.center,
      position: Vector2(28, 24),
      size: effectSize,
    );

    _attackEffect = effect;
    add(effect);
  }

  void _clearAttackEffect() {
    _attackEffect?.removeFromParent();
    _attackEffect = null;
  }

  void _cancelAttack() {
    _rollTimer = 0.0;
    _rollSfxTimer = 0.0;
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
