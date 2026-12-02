import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:flame/cache.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

part 'animations.dart';
part 'attack_mixin.dart';
part 'dust_particle.dart';
part 'stats_mixin.dart';
part 'thrown_sword.dart';

enum CaptainClownNoseState {
  idle,
  running,
  jumping,
  falling,
  ground,
  hit,
  deadHit,
  deadGround,
  attack1,
  attack2,
  attack3,
  airAttack1,
  airAttack2,
  throwSword,
}

class CaptainClownNose extends SpriteAnimationGroupComponent<CaptainClownNoseState>
    with
        HasGameReference<TreasureHuntersGame>,
        KeyboardHandler,
        CollisionCallbacks,
        PhysicsMixin,
        JumpMixin,
        RiverpodMixin,
        GameAudioMixin,
        _AttackMixin,
        _StatsMixin {
  new({super.position}) : super(size: Vector2(64, 40), anchor: Anchor.center);

  static const double _knockbackSpeed = 130.0;
  static const double _knockbackHopVelocity = -150.0;

  HorizontalDirection horizontalDirection = HorizontalDirection.none;
  late RectangleHitbox hitbox;
  late final Map<CaptainClownNoseState, SpriteAnimation> _withSwordAnimations;
  late final Map<CaptainClownNoseState, SpriteAnimation> _withoutSwordAnimations;
  double _knockbackDirection = 0.0;
  bool _deadHitFinished = false;
  bool _isVictoryIdle = false;
  bool _swordReleasedInThrow = false;

  @override
  bool get isControlLocked => _isVictoryIdle;

  void enterIdleMode() {
    if (_isVictoryIdle || isDead) return;

    _isVictoryIdle = true;
    horizontalDirection = HorizontalDirection.none;
    _knockbackDirection = 0.0;
    velocity.x = 0.0;
    if (isAttacking) cancelAttack();
    clearAirComboPose();
    if (_isThrowingSword) {
      current = CaptainClownNoseState.idle;
      _finalizePendingSwordThrow();
    } else if (isOnGround) {
      current = CaptainClownNoseState.idle;
    }
  }

  @override
  double get movementSpeed => moveSpeed * speedMultiplier;

  $AssetsAudiosSfxPlayerGen get _sfx => Assets.audios.sfx.player;
  @protected
  @override
  List<String> get sfxPool => <String>[..._sfx.values, Assets.audios.sfx.items.use.potion];

  @override
  bool get hasSword => ref.read(levelSessionProvider).hasSword;
  set hasSword(bool value) {
    if (hasSword == value) return;

    _swordReleasedInThrow = false;
    ref.read(levelSessionProvider.notifier).hasSword = value;
    _applyAnimationSet(value);
  }

  @override
  void onAttackHit(PositionComponent target) {
    super.onAttackHit(target);

    if (target is ProjectileMixin) {
      if (target.isProjectileActive && target.isDestructible) target.destroyProjectile();
      return;
    }

    if (target is DamageableMixin) target.takeDamage(1);
  }

  bool get _isThrowingSword => current == CaptainClownNoseState.throwSword;
  bool get _isHit => current == CaptainClownNoseState.hit;

  void throwSword() {
    if (_isVictoryIdle || isDead || !hasSword || isAttacking || _isThrowingSword || _isHit) return;

    _swordReleasedInThrow = false;
    current = CaptainClownNoseState.throwSword;
  }

  void _finalizePendingSwordThrow() {
    if (!_swordReleasedInThrow) return;
    _swordReleasedInThrow = false;
    _applyAnimationSet(hasSword);
  }

  @override
  void onHit({bool knockback = false, double? sourceX}) {
    if (isAttacking) cancelAttack();
    clearAirComboPose();
    if (_swordReleasedInThrow) {
      current = CaptainClownNoseState.idle;
      _finalizePendingSwordThrow();
    }
    playSfx(_sfx.hit);
    _applyHitKnockback(knockback: knockback, sourceX: sourceX);

    current = CaptainClownNoseState.hit;
  }

  @override
  void onDeath({bool knockback = false, double? sourceX}) {
    if (isAttacking) cancelAttack();
    clearAirComboPose();
    if (_swordReleasedInThrow) {
      current = CaptainClownNoseState.idle;
      _finalizePendingSwordThrow();
    }
    horizontalDirection = HorizontalDirection.none;
    _deadHitFinished = false;
    playSfx(_sfx.death);
    _applyHitKnockback(knockback: knockback, sourceX: sourceX);

    current = CaptainClownNoseState.deadHit;
  }

  void _applyHitKnockback({required bool knockback, double? sourceX}) {
    if (knockback) {
      final double playerCenterX = hitbox.isMounted ? hitbox.toAbsoluteRect().center.dx : position.x;
      _knockbackDirection = sourceX != null
          ? (playerCenterX < sourceX ? -1.0 : 1.0)
          : (isFlippedHorizontally ? 1.0 : -1.0);
      velocity.setValues(_knockbackDirection * _knockbackSpeed, _knockbackHopVelocity);
      isOnGround = false;
      isOnPlatform = false;
    } else {
      _knockbackDirection = 0.0;
      velocity.setZero();
    }
  }

  @override
  void onLoad() {
    super.onLoad();

    hitbox = RectangleHitbox(
      anchor: Anchor.center,
      position: Vector2(size.x / 2, size.y / 2),
      size: Vector2(size.x * .3, size.y * .6),
    );

    add(hitbox);

    final (
      :Map<CaptainClownNoseState, SpriteAnimation> withSword,
      :Map<CaptainClownNoseState, SpriteAnimation> withoutSword,
    ) = _loadAnimations(
      game.images,
    );
    _withSwordAnimations = withSword;
    _withoutSwordAnimations = withoutSword;

    _applyAnimationSet(hasSword);
    current = CaptainClownNoseState.idle;
  }

  void _applyAnimationSet(bool withSword) {
    animations = withSword ? _withSwordAnimations : _withoutSwordAnimations;
    _setupAnimationCallbacks();
  }

  void _setupAnimationCallbacks() {
    animationTickers?[CaptainClownNoseState.running]?.onFrame = (int index) {
      if (index == 2 || index == 5) {
        playSfx(_sfx.stepGrass);
        _spawnDust(_DustParticle.run);
      }
    };

    animationTickers?[CaptainClownNoseState.ground]?.onComplete = () {
      if (isOnGround && horizontalDirection.value == 0) current = CaptainClownNoseState.idle;
    };

    animationTickers?[CaptainClownNoseState.throwSword]
      ?..onFrame = (int index) {
        if (index == 1) {
          final HorizontalDirection direction = isFlippedHorizontally
              ? HorizontalDirection.left
              : HorizontalDirection.right;
          _swordReleasedInThrow = true;
          ref.read(levelSessionProvider.notifier).hasSword = false;
          playSfx(_sfx.throwSword);
          parent?.add(
            _ThrownSword(
              position: Vector2(position.x + (hitbox.size.x / 2 + 10) * direction.value, position.y),
              direction: direction,
            ),
          );
        }
      }
      ..onComplete = () {
        current = CaptainClownNoseState.idle;
        _finalizePendingSwordThrow();
      };

    animationTickers?[CaptainClownNoseState.hit]?.onComplete = () {
      _knockbackDirection = 0.0;
      if (_isHit) current = CaptainClownNoseState.idle;
    };

    animationTickers?[CaptainClownNoseState.deadHit]?.onComplete = () {
      _deadHitFinished = true;
      add(
        Dialogue.dead(
          position: Vector2(size.x / 2, size.y / 5),
          onComplete: () => game.overlays.add(GameOver.overlayKey),
        ),
      );
    };

    setupAttackCallbacks();
  }

  @override
  void update(double dt) {
    super.update(dt);

    final LevelWorld? world = parent is LevelWorld ? parent as LevelWorld : findParent<LevelWorld>();
    final double? seaLimitY = world != null ? world.mapSize.y - 16 : null;

    if (isDead) {
      if (current == CaptainClownNoseState.deadHit) {
        if (seaLimitY != null && position.y >= seaLimitY) {
          position.y = seaLimitY;
          velocity.setZero();
          _knockbackDirection = 0.0;
          if (_deadHitFinished) current = CaptainClownNoseState.deadGround;
          return;
        }
        final double horizontalMovement = _knockbackDirection != 0.0
            ? _knockbackDirection * (_knockbackSpeed / movementSpeed)
            : 0.0;
        updatePhysics(dt: dt, horizontalMovement: horizontalMovement, hitbox: hitbox);
        if (isOnGround) {
          _knockbackDirection = 0.0;
          if (_deadHitFinished) current = CaptainClownNoseState.deadGround;
        }
      }
      return;
    }

    if (seaLimitY != null && position.y > seaLimitY) {
      position.y = seaLimitY;
      velocity.setZero();
      hit(maxLife, knockback: false);
      return;
    }

    if (_isVictoryIdle) {
      if (!isOnGround) {
        updatePhysics(dt: dt, horizontalMovement: 0.0, hitbox: hitbox);
      } else {
        velocity.setZero();
      }
      if (isOnGround && current != CaptainClownNoseState.idle) {
        current = CaptainClownNoseState.idle;
      }
      return;
    }

    if (_isHit) {
      if (_knockbackDirection != 0.0) {
        final double horizontalMovement = _knockbackDirection * (_knockbackSpeed / movementSpeed);
        updatePhysics(dt: dt, horizontalMovement: horizontalMovement, hitbox: hitbox);
        if (isOnGround) _knockbackDirection = 0.0;
      }
      return;
    }

    final bool wasOnGround = isOnGround;
    final bool isLockedOnGround = (isAttacking && !isAirAttack) || (_isThrowingSword && isOnGround);
    updatePhysics(
      dt: dt,
      horizontalMovement: isLockedOnGround ? 0 : horizontalDirection.value.toDouble(),
      hitbox: hitbox,
    );

    final bool justLanded = !wasOnGround && isOnGround;
    if (justLanded) _onLanded();

    _updateAnimationState(justLanded: justLanded);
    _handleFlipping();
  }

  void _onLanded() {
    if (isAirAttack) cancelAttack();
    playSfx(_sfx.stepGrass);
    _spawnDust(_DustParticle.ground);
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    if (!_isVictoryIdle && !isDead && !isInvulnerable && other is HazardMixin && other.isHazardActive) {
      hit(other.contactDamage, knockback: other.appliesKnockback, sourceX: other.toAbsoluteRect().center.dx);
    }
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    horizontalDirection = HorizontalDirection.none;

    if (_isVictoryIdle || isDead || keysPressed.isEmpty) return super.onKeyEvent(event, keysPressed);

    final bool isLeftPressed = ActionKey.moveLeft.isPressed(keysPressed);
    final bool isRightPressed = ActionKey.moveRight.isPressed(keysPressed);
    final bool isJumpPressed = ActionKey.jump.isJustPressed(event);
    final bool isDownPressed = ActionKey.dropDown.isJustPressed(event);

    if (isLeftPressed || isRightPressed) {
      horizontalDirection = isLeftPressed && isRightPressed
          ? HorizontalDirection.none
          : isLeftPressed
          ? HorizontalDirection.left
          : HorizontalDirection.right;
    }
    if (isJumpPressed) jump();
    if (isDownPressed && !_isHit) dropDown();

    return super.onKeyEvent(event, keysPressed);
  }

  @override
  bool jump({double strength = 1.0}) {
    if (_isVictoryIdle || isDead || _isHit) return false;

    final bool wasOnGround = isOnGround;
    final bool wasJumped = super.jump(strength: strength);

    if (wasJumped) {
      playSfx(_sfx.jump);
      if (wasOnGround) _spawnDust(_DustParticle.jump);
      if (isAirAttack) cancelAttack();
      clearAirComboPose();
    }

    return wasJumped;
  }

  void _handleFlipping() {
    if ((isAttacking && !isAirAttack) || _isThrowingSword) return;

    if (horizontalDirection.isLeft && !isFlippedHorizontally) {
      flipHorizontallyAroundCenter();
    } else if (horizontalDirection.isRight && isFlippedHorizontally) {
      flipHorizontallyAroundCenter();
    }
  }

  void _updateAnimationState({required bool justLanded}) {
    if (isAttacking || _isThrowingSword) return;

    if (!isOnGround) {
      if (holdAirComboPose) return;

      current = velocity.y < 0 ? CaptainClownNoseState.jumping : CaptainClownNoseState.falling;
      return;
    }

    if (horizontalDirection.value != 0) {
      current = CaptainClownNoseState.running;
      return;
    }

    if (justLanded) {
      current = CaptainClownNoseState.ground;
    } else if (current != CaptainClownNoseState.ground) {
      current = CaptainClownNoseState.idle;
    }
  }

  void _spawnDust(_DustParticle type) {
    parent?.add(
      _DustParticleEffect(
        type: type,
        position: Vector2(position.x, position.y + hitbox.size.y / 2),
        flipped: type == _DustParticle.run && isFlippedHorizontally,
      ),
    );
  }
}
