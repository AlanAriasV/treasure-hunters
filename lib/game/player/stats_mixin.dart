part of 'captain_clown_nose.dart';

mixin _StatsMixin on SpriteAnimationGroupComponent<CaptainClownNoseState>, RiverpodMixin, GameAudioMixin {
  static const double _invulnerabilityDuration = 0.85;
  static const double _blinkInterval = 0.08;
  static const Duration _speedBuffDuration = Duration(seconds: 8);

  TimerComponent? _speedBuffTimer;
  TimerComponent? _invulnerabilityTimer;
  TimerComponent? _blinkTimer;

  bool _isInvulnerable = false;
  bool get isInvulnerable => _isInvulnerable;

  CaptainClownNoseStats get _statsNotifier => ref.read(captainClownNoseStatsProvider.notifier);
  double get maxLife => CaptainClownNoseStatsState.maxLife;
  double get life => ref.read(captainClownNoseLifeProvider);
  double get speedMultiplier => ref.read(captainClownNoseSpeedMultiplierProvider);
  bool get isDead => life <= 0;

  void onHit({bool knockback = false, double? sourceX}) {}
  void onDeath({bool knockback = false, double? sourceX}) {}

  void hit(double damage, {bool knockback = false, double? sourceX}) {
    if (isDead || _isInvulnerable) return;

    _statsNotifier.applyDamage(damage);
    if (isDead) {
      _endInvulnerability();
      onDeath(knockback: knockback, sourceX: sourceX);
    } else {
      _startInvulnerability();
      onHit(knockback: knockback, sourceX: sourceX);
    }
  }

  void heal(double amount) => _statsNotifier.applyHeal(amount);

  bool usePotion(PotionType type) {
    if (isDead) return false;
    if ((type.isHealing || type.isMajorHealing) && life >= maxLife) return false;

    final bool consumed = ref.read(levelSessionProvider.notifier).usePotion(type);
    if (!consumed) return false;

    switch (type) {
      case PotionType.healing:
      case PotionType.majorHealing:
        heal(type.value);
      case PotionType.speed:
        boostSpeed(type.value, duration: _speedBuffDuration);
    }

    playSfx(Assets.audios.sfx.items.use.potion);
    return true;
  }

  void boostSpeed(double amount, {required Duration duration}) {
    _statsNotifier.applySpeedBuff(amount);

    _speedBuffTimer?.removeFromParent();
    _speedBuffTimer = TimerComponent(
      period: duration.inMilliseconds / 1000.0,
      removeOnFinish: true,
      onTick: () {
        _statsNotifier.resetSpeedBuff();
        _speedBuffTimer = null;
      },
    );
    add(_speedBuffTimer!);
  }

  void _startInvulnerability({double duration = _invulnerabilityDuration}) {
    _isInvulnerable = true;
    opacity = 0.4;

    _blinkTimer?.removeFromParent();
    _blinkTimer = TimerComponent(
      period: _blinkInterval,
      repeat: true,
      onTick: () => opacity = opacity < 1.0 ? 1.0 : 0.4,
    );
    add(_blinkTimer!);

    _invulnerabilityTimer?.removeFromParent();
    _invulnerabilityTimer = TimerComponent(period: duration, removeOnFinish: true, onTick: _endInvulnerability);
    add(_invulnerabilityTimer!);
  }

  void _endInvulnerability() {
    _isInvulnerable = false;
    _invulnerabilityTimer = null;
    _blinkTimer?.removeFromParent();
    _blinkTimer = null;
    opacity = 1.0;
  }
}
