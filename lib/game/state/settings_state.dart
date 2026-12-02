import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive_ce/hive.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:treasure_hunters/core/core.dart';

part 'settings_state.freezed.dart';
part 'settings_state.g.dart';

@freezed
@HiveType(typeId: 2)
abstract class SettingsState with _$SettingsState {
  const factory SettingsState({@HiveField(0) @Default(100) int music, @HiveField(1) @Default(100) int sfx}) =
      _SettingsState;
}

@Riverpod(keepAlive: true)
class Settings extends _$Settings {
  static const String boxName = 'settings_box';
  static const String settingsKey = 'settings';

  @override
  SettingsState build() {
    if (Hive.isBoxOpen(boxName)) return _box.get(settingsKey) ?? const SettingsState();

    return const SettingsState();
  }

  Box<SettingsState> get _box => Hive.box<SettingsState>(boxName);

  void _save() {
    if (Hive.isBoxOpen(boxName)) _box.put(settingsKey, state);
  }

  set musicVolume(int volume) {
    requireNonNegative(volume, 'volume');

    final int clamped = volume.clamp(0, 100);
    if (clamped == state.music) return;

    state = state.copyWith(music: clamped);

    _save();
  }

  void increaseMusicVolume(int volume) => musicVolume = (state.music + volume).clamp(0, 100);

  void decreaseMusicVolume(int volume) => musicVolume = (state.music - volume).clamp(0, 100);

  set sfxVolume(int volume) {
    requireNonNegative(volume, 'volume');

    final int clamped = volume.clamp(0, 100);
    if (clamped == state.sfx) return;

    state = state.copyWith(sfx: clamped);

    _save();
  }

  void increaseSfxVolume(int volume) => sfxVolume = (state.sfx + volume).clamp(0, 100);

  void decreaseSfxVolume(int volume) => sfxVolume = (state.sfx - volume).clamp(0, 100);
}

@Riverpod(keepAlive: true, name: 'musicVolumeProvider')
int _musicVolume(Ref ref) => ref.watch(settingsProvider.select((SettingsState settings) => settings.music));

@Riverpod(keepAlive: true, name: 'sfxVolumeProvider')
int _sfxVolume(Ref ref) => ref.watch(settingsProvider.select((SettingsState settings) => settings.sfx));
