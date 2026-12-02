import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

part 'level_session.freezed.dart';
part 'level_session.g.dart';

@freezed
abstract class LevelSessionState with _$LevelSessionState {
  const factory LevelSessionState({
    @Default('') String levelId,
    @Default(0) int coins,
    @Default(0) int diamonds,
    @Default(<int>{}) Set<int> alreadyUnlockedSkulls,
    @Default(<int>{}) Set<int> collectedSkulls,
    // @Default(0) int mapFragments,
    @Default(0) int healingPotions,
    @Default(0) int majorHealingPotions,
    @Default(0) int speedPotions,
    @Default(true) bool hasSword,
    @Default(false) bool hasChestKey,
    @Default(false) bool isLevelCompleted,
  }) = _LevelSessionState;
}

@Riverpod(keepAlive: true)
class LevelSession extends _$LevelSession {
  @override
  LevelSessionState build() => const LevelSessionState();

  void startLevel(String levelId) {
    final GameProfileState profile = ref.read(gameProfileProvider);

    final Set<int> previouslyUnlocked = profile.levelsProgress[levelId]?.unlockedSkulls ?? <int>{};

    state = LevelSessionState(
      levelId: levelId,
      alreadyUnlockedSkulls: previouslyUnlocked,
      collectedSkulls: <int>{},
      healingPotions: profile.healingPotions,
      majorHealingPotions: profile.majorHealingPotions,
      speedPotions: profile.speedPotions,
    );
  }

  void addCoins([int amount = 1]) {
    requireNonNegative(amount, 'amount', 'Cannot add negative amounts');

    state = state.copyWith(coins: state.coins + amount);
  }

  void addDiamonds([int amount = 1]) {
    requireNonNegative(amount, 'amount', 'Cannot add negative amounts');

    state = state.copyWith(diamonds: state.diamonds + amount);
  }

  void collectSkull(int skullIndex) =>
      state = state.copyWith(collectedSkulls: <int>{...state.collectedSkulls, skullIndex});

  void addPotion(PotionType type, [int amount = 1]) {
    requireNonNegative(amount, 'amount', 'Cannot add negative amounts');

    state = switch (type) {
      PotionType.healing => state.copyWith(healingPotions: state.healingPotions + amount),
      PotionType.majorHealing => state.copyWith(majorHealingPotions: state.majorHealingPotions + amount),
      PotionType.speed => state.copyWith(speedPotions: state.speedPotions + amount),
    };
  }

  bool usePotion(PotionType type) {
    final LevelSessionState? newState = switch (type) {
      PotionType.healing when state.healingPotions > 0 => state.copyWith(healingPotions: state.healingPotions - 1),
      PotionType.majorHealing when state.majorHealingPotions > 0 => state.copyWith(
        majorHealingPotions: state.majorHealingPotions - 1,
      ),
      PotionType.speed when state.speedPotions > 0 => state.copyWith(speedPotions: state.speedPotions - 1),
      _ => null,
    };

    if (newState == null) return false;

    state = newState;

    return true;
  }

  set hasSword(bool value) {
    if (state.hasSword == value) return;

    state = state.copyWith(hasSword: value);
  }

  set hasChestKey(bool value) {
    if (state.hasChestKey == value) return;

    state = state.copyWith(hasChestKey: value);
  }

  void completeLevel() {
    if (state.isLevelCompleted) return;

    state = state.copyWith(isLevelCompleted: true);

    if (state.levelId.isNotEmpty) {
      ref.read(gameProfileProvider.notifier).commitLevelBooty(
        levelId: state.levelId,
        coins: state.coins,
        newSkulls: state.collectedSkulls,
        diamonds: state.diamonds,
        healingPotions: state.healingPotions,
        majorHealingPotions: state.majorHealingPotions,
        speedPotions: state.speedPotions,
      );
    }
  }

  void reset() => state = const LevelSessionState();
}

@Riverpod(name: 'collectedSkullsProvider')
Set<int> _collectedSkulls(Ref ref) =>
    ref.watch(levelSessionProvider.select((LevelSessionState state) => state.collectedSkulls));

@Riverpod(name: 'coinsCountProvider')
int _coinsCount(Ref ref) => ref.watch(levelSessionProvider.select((LevelSessionState state) => state.coins));

@Riverpod(name: 'diamondsCountProvider')
int _diamondsCount(Ref ref) => ref.watch(levelSessionProvider.select((LevelSessionState state) => state.diamonds));

@Riverpod(name: 'potionCountProvider')
int _potionCount(Ref ref, PotionType type) => ref.watch(
  levelSessionProvider.select(
    (LevelSessionState s) => switch (type) {
      PotionType.healing => s.healingPotions,
      PotionType.majorHealing => s.majorHealingPotions,
      PotionType.speed => s.speedPotions,
    },
  ),
);

@Riverpod(name: 'hasSwordProvider')
bool _hasSword(Ref ref) => ref.watch(levelSessionProvider.select((LevelSessionState state) => state.hasSword));

@Riverpod(name: 'hasChestKeyProvider')
bool _hasChestKey(Ref ref) => ref.watch(levelSessionProvider.select((LevelSessionState state) => state.hasChestKey));

@Riverpod(name: 'isLevelCompletedProvider')
bool _isLevelCompleted(Ref ref) =>
    ref.watch(levelSessionProvider.select((LevelSessionState state) => state.isLevelCompleted));
