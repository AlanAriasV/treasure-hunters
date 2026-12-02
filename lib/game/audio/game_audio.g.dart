// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_audio.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(GameAudio)
final gameAudioProvider = GameAudioProvider._();

final class GameAudioProvider extends $NotifierProvider<GameAudio, void> {
  GameAudioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gameAudioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gameAudioHash();

  @$internal
  @override
  GameAudio create() => GameAudio();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$gameAudioHash() => r'0ebcad0fc581939a0e3549876d71062b1c1eac0c';

abstract class _$GameAudio extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
