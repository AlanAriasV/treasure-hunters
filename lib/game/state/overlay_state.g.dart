// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overlay_state.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(OverlayVisible)
final overlayVisibleProvider = OverlayVisibleFamily._();

final class OverlayVisibleProvider
    extends $NotifierProvider<OverlayVisible, bool> {
  OverlayVisibleProvider._({
    required OverlayVisibleFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'overlayVisibleProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$overlayVisibleHash();

  @override
  String toString() {
    return r'overlayVisibleProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  OverlayVisible create() => OverlayVisible();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is OverlayVisibleProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$overlayVisibleHash() => r'4fd264520790ef6740834341f0ac6189b05f5e7a';

final class OverlayVisibleFamily extends $Family
    with $ClassFamilyOverride<OverlayVisible, bool, bool, bool, String> {
  OverlayVisibleFamily._()
    : super(
        retry: null,
        name: r'overlayVisibleProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  OverlayVisibleProvider call(String overlayKey) =>
      OverlayVisibleProvider._(argument: overlayKey, from: this);

  @override
  String toString() => r'overlayVisibleProvider';
}

abstract class _$OverlayVisible extends $Notifier<bool> {
  late final _$args = ref.$arg as String;
  String get overlayKey => _$args;

  bool build(String overlayKey);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
