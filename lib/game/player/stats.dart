import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:treasure_hunters/core/core.dart';

part 'stats.freezed.dart';
part 'stats.g.dart';

@freezed
abstract class CaptainClownNoseStatsState with _$CaptainClownNoseStatsState {
  static const double maxLife = 100.0;

  const factory CaptainClownNoseStatsState({
    @Default(CaptainClownNoseStatsState.maxLife) double life,
    @Default(1.0) double speedMultiplier,
  }) = _CaptainClownNoseStatsState;
}

@Riverpod(keepAlive: true)
class CaptainClownNoseStats extends _$CaptainClownNoseStats {
  @override
  CaptainClownNoseStatsState build() => const CaptainClownNoseStatsState();

  set _life(double life) => state = state.copyWith(life: life.clamp(0.0, CaptainClownNoseStatsState.maxLife));

  void applyDamage(double damage) {
    requireNonNegative(damage, 'damage');

    _life = state.life - damage;
  }

  void applyHeal(double amount) {
    requireNonNegative(amount, 'amount');

    _life = state.life + amount;
  }

  void applySpeedBuff(double amount) {
    requireNonNegative(amount, 'amount');

    state = state.copyWith(speedMultiplier: amount);
  }

  void resetSpeedBuff() => state = state.copyWith(speedMultiplier: 1.0);

  void reset() => state = const CaptainClownNoseStatsState();
}

@Riverpod(keepAlive: true, name: 'captainClownNoseLifeProvider')
double _captainClownNoseLife(Ref ref) =>
    ref.watch(captainClownNoseStatsProvider.select((CaptainClownNoseStatsState state) => state.life));

@Riverpod(keepAlive: true, name: 'captainClownNoseSpeedMultiplierProvider')
double _captainClownNoseSpeedMultiplier(Ref ref) =>
    ref.watch(captainClownNoseStatsProvider.select((CaptainClownNoseStatsState state) => state.speedMultiplier));
