part of 'captain_clown_nose.dart';

typedef _AttackSpec = ({
  int activeFrame,
  Vector2 hitboxPosition,
  Vector2 hitboxSize,
  String effectPath,
  int effectFrames,
  Vector2 effectPosition,
  Vector2 effectSize,
});

mixin _AttackMixin
    on SpriteAnimationGroupComponent<CaptainClownNoseState>, HasGameReference<TreasureHuntersGame>, GameAudioMixin {
  static const int _maxGroundCombo = 3;
  static const int _maxAirCombo = 2;
  static const double _comboWindowDuration = 0.5;

  static final $AssetsImagesSpritesheetsCaptainClownNoseSwordEffectsGen _swordEffects =
      Assets.images.spritesheets.captainClownNose.sword.effects;

  static final Map<CaptainClownNoseState, _AttackSpec> _attackSpecs = <CaptainClownNoseState, _AttackSpec>{
    CaptainClownNoseState.attack1: (
      activeFrame: 1,
      hitboxPosition: Vector2(40, 16),
      hitboxSize: Vector2(30, 16),
      effectPath: _swordEffects.attack1.path,
      effectFrames: 3,
      effectPosition: Vector2(46, 15),
      effectSize: Vector2(28, 17),
    ),
    CaptainClownNoseState.attack2: (
      activeFrame: 1,
      hitboxPosition: Vector2(42, 10),
      hitboxSize: Vector2(24, 30),
      effectPath: _swordEffects.attack2.path,
      effectFrames: 3,
      effectPosition: Vector2(37, 4),
      effectSize: Vector2(38, 37),
    ),
    CaptainClownNoseState.attack3: (
      activeFrame: 1,
      hitboxPosition: Vector2(40, 1),
      hitboxSize: Vector2(25, 30),
      effectPath: _swordEffects.attack3.path,
      effectFrames: 3,
      effectPosition: Vector2(32, -1),
      effectSize: Vector2(42, 36),
    ),
    CaptainClownNoseState.airAttack1: (
      activeFrame: 0,
      hitboxPosition: Vector2(18, 20),
      hitboxSize: Vector2(33, 21),
      effectPath: _swordEffects.airAttack1.path,
      effectFrames: 2,
      effectPosition: Vector2(28, 19),
      effectSize: Vector2(22, 26),
    ),
    CaptainClownNoseState.airAttack2: (
      activeFrame: 0,
      hitboxPosition: Vector2(26, 19),
      hitboxSize: Vector2(31, 22),
      effectPath: _swordEffects.airAttack2.path,
      effectFrames: 2,
      effectPosition: Vector2(28, 20),
      effectSize: Vector2(31, 23),
    ),
  };

  late final AttackHitbox _attackHitbox = AttackHitbox(onHit: onAttackHit);
  SpriteAnimationComponent? _swordEffect;

  bool isAttacking = false;
  bool isAirAttack = false;
  bool holdAirComboPose = false;
  int _groundStep = 0;
  int _airAttackCount = 0;
  double _comboResetTimer = 0;

  bool get isOnGround;
  bool get hasSword;
  bool get isDead;
  bool get isControlLocked;

  @override
  void onLoad() {
    super.onLoad();

    add(_attackHitbox);
  }

  void onAttackHit(PositionComponent target) {}

  void setupAttackCallbacks() {
    for (final MapEntry<CaptainClownNoseState, _AttackSpec> entry in _attackSpecs.entries) {
      final _AttackSpec spec = entry.value;
      animationTickers?[entry.key]?.onFrame = (int index) {
        if (index == spec.activeFrame) {
          _attackHitbox.activate(position: spec.hitboxPosition, size: spec.hitboxSize);
          playSfx(Assets.audios.sfx.player.attack);
        } else {
          _attackHitbox.deactivate();
        }
      };
      animationTickers?[entry.key]?.onComplete = finishAttack;
    }
  }

  void clearAirComboPose() => holdAirComboPose = false;

  void attack() {
    if (isOnGround) _airAttackCount = 0;
    if (isControlLocked ||
        isDead ||
        !hasSword ||
        isAttacking ||
        current == CaptainClownNoseState.throwSword ||
        current == CaptainClownNoseState.hit) {
      return;
    }

    final bool isAir = !isOnGround;
    if (isAir && _airAttackCount >= _maxAirCombo) return;

    isAttacking = true;
    isAirAttack = isAir;
    holdAirComboPose = false;
    _comboResetTimer = 0;

    final int step;
    if (isAir) {
      step = _airAttackCount;
      _airAttackCount++;
    } else {
      step = _groundStep % _maxGroundCombo;
      _groundStep = (step + 1) % _maxGroundCombo;
    }

    final CaptainClownNoseState attackState = isAir
        ? switch (step) {
            0 => CaptainClownNoseState.airAttack1,
            _ => CaptainClownNoseState.airAttack2,
          }
        : switch (step) {
            0 => CaptainClownNoseState.attack1,
            1 => CaptainClownNoseState.attack2,
            _ => CaptainClownNoseState.attack3,
          };

    current = attackState;
    _spawnSwordEffect(attackState);
  }

  void _spawnSwordEffect(CaptainClownNoseState attackState) {
    _clearSwordEffect();

    final _AttackSpec? spec = _attackSpecs[attackState];
    if (spec == null) return;

    final SpriteAnimationComponent effect = SpriteAnimationComponent(
      animation: _createAnimation(
        game.images,
        path: spec.effectPath,
        amount: spec.effectFrames,
        textureSize: spec.effectSize,
        loop: false,
      ),
      position: spec.effectPosition.clone(),
      size: spec.effectSize.clone(),
      removeOnFinish: true,
    );

    _swordEffect = effect;
    add(effect);
  }

  void _clearSwordEffect() {
    _swordEffect?.removeFromParent();
    _swordEffect = null;
  }

  void finishAttack() {
    if (!isAttacking) return;

    _attackHitbox.deactivate();

    final bool wasAir = isAirAttack;
    isAttacking = false;
    isAirAttack = false;

    if (wasAir) {
      holdAirComboPose = _airAttackCount < _maxAirCombo;
    } else {
      _comboResetTimer = _comboWindowDuration;
    }
  }

  void cancelAttack() {
    _attackHitbox.deactivate();
    _clearSwordEffect();

    if (!isAttacking) return;

    isAttacking = false;
    isAirAttack = false;
    holdAirComboPose = false;
    _groundStep = 0;
    _comboResetTimer = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isOnGround) {
      _airAttackCount = 0;
      holdAirComboPose = false;
    }

    if (!isAttacking && _comboResetTimer > 0) {
      _comboResetTimer -= dt;
      if (_comboResetTimer <= 0) _groundStep = 0;
    }
  }
}
