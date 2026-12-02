// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_profile.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GameProfileStateAdapter extends TypeAdapter<GameProfileState> {
  @override
  final typeId = 0;

  @override
  GameProfileState read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GameProfileState(
      totalCoins: fields[0] == null ? 0 : (fields[0] as num).toInt(),
      totalDiamonds: fields[2] == null ? 0 : (fields[2] as num).toInt(),
      healingPotions: fields[3] == null ? 0 : (fields[3] as num).toInt(),
      majorHealingPotions: fields[4] == null ? 0 : (fields[4] as num).toInt(),
      speedPotions: fields[5] == null ? 0 : (fields[5] as num).toInt(),
      levelsProgress: fields[7] == null
          ? {}
          : (fields[7] as Map).cast<String, LevelRecord>(),
    );
  }

  @override
  void write(BinaryWriter writer, GameProfileState obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.totalCoins)
      ..writeByte(2)
      ..write(obj.totalDiamonds)
      ..writeByte(3)
      ..write(obj.healingPotions)
      ..writeByte(4)
      ..write(obj.majorHealingPotions)
      ..writeByte(5)
      ..write(obj.speedPotions)
      ..writeByte(7)
      ..write(obj.levelsProgress);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameProfileStateAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LevelRecordAdapter extends TypeAdapter<LevelRecord> {
  @override
  final typeId = 1;

  @override
  LevelRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LevelRecord(
      completed: fields[0] == null ? false : fields[0] as bool,
      unlockedSkulls: fields[1] == null ? {} : (fields[1] as Set).cast<int>(),
      bestScore: fields[2] == null ? 0 : (fields[2] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, LevelRecord obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.completed)
      ..writeByte(1)
      ..write(obj.unlockedSkulls)
      ..writeByte(2)
      ..write(obj.bestScore);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LevelRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(GameProfile)
final gameProfileProvider = GameProfileProvider._();

final class GameProfileProvider
    extends $NotifierProvider<GameProfile, GameProfileState> {
  GameProfileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gameProfileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gameProfileHash();

  @$internal
  @override
  GameProfile create() => GameProfile();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GameProfileState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GameProfileState>(value),
    );
  }
}

String _$gameProfileHash() => r'2c600dd86fbc1531f40c0610d21244b41a8c8262';

abstract class _$GameProfile extends $Notifier<GameProfileState> {
  GameProfileState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GameProfileState, GameProfileState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GameProfileState, GameProfileState>,
              GameProfileState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
