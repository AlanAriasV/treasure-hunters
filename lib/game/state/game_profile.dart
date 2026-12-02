import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive_ce/hive.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'game_profile.freezed.dart';
part 'game_profile.g.dart';

@freezed
@HiveType(typeId: 0)
abstract class GameProfileState with _$GameProfileState {
  const factory GameProfileState({
    @HiveField(0) @Default(0) int totalCoins,
    @HiveField(2) @Default(0) int totalDiamonds,
    @HiveField(3) @Default(0) int healingPotions,
    @HiveField(4) @Default(0) int majorHealingPotions,
    @HiveField(5) @Default(0) int speedPotions,
    @HiveField(7) @Default(<String, LevelRecord>{}) Map<String, LevelRecord> levelsProgress,
  }) = _GameProfileState;
}

@freezed
@HiveType(typeId: 1)
abstract class LevelRecord with _$LevelRecord {
  const factory LevelRecord({
    @HiveField(0) @Default(false) bool completed,
    @HiveField(1) @Default(<int>{}) Set<int> unlockedSkulls,
    @HiveField(2) @Default(0) int bestScore,
  }) = _LevelRecord;
}

@Riverpod(keepAlive: true)
class GameProfile extends _$GameProfile {
  static const String boxName = 'game_profile_box';
  static const String profileKey = 'current_profile';

  @override
  GameProfileState build() {
    if (Hive.isBoxOpen(boxName)) return _box.get(profileKey) ?? const GameProfileState();

    return const GameProfileState();
  }

  Box<GameProfileState> get _box => Hive.box<GameProfileState>(boxName);

  void _save(GameProfileState newState) {
    state = newState;

    if (Hive.isBoxOpen(boxName)) _box.put(profileKey, newState);
  }

  void commitLevelBooty({
    required String levelId,
    required int coins,
    required Set<int> newSkulls,
    required int diamonds,
    required int healingPotions,
    required int majorHealingPotions,
    required int speedPotions,
  }) {
    final LevelRecord currentRecord = state.levelsProgress[levelId] ?? const LevelRecord();
    final Set<int> updatedSkulls = <int>{...currentRecord.unlockedSkulls, ...newSkulls};

    _save(
      state.copyWith(
        totalCoins: state.totalCoins + coins,
        totalDiamonds: state.totalDiamonds + diamonds,
        levelsProgress: <String, LevelRecord>{
          ...state.levelsProgress,
          levelId: currentRecord.copyWith(completed: true, unlockedSkulls: updatedSkulls),
        },
        healingPotions: healingPotions,
        majorHealingPotions: majorHealingPotions,
        speedPotions: speedPotions,
      ),
    );
  }

  void addCoins(int amount) {
    _save(state.copyWith(totalCoins: state.totalCoins + amount));
  }

  void addDiamonds(int amount) {
    _save(state.copyWith(totalDiamonds: state.totalDiamonds + amount));
  }

  void addHealingPotion([int amount = 1]) {
    _save(state.copyWith(healingPotions: state.healingPotions + amount));
  }

  bool useHealingPotion() {
    if (state.healingPotions <= 0) return false;
    _save(state.copyWith(healingPotions: state.healingPotions - 1));
    return true;
  }

  void addSpeedPotion([int amount = 1]) {
    _save(state.copyWith(speedPotions: state.speedPotions + amount));
  }

  bool useSpeedPotion() {
    if (state.speedPotions <= 0) return false;
    _save(state.copyWith(speedPotions: state.speedPotions - 1));
    return true;
  }

  bool isSkullUnlocked(String levelId, int skullIndex) {
    return state.levelsProgress[levelId]?.unlockedSkulls.contains(skullIndex) ?? false;
  }
}
