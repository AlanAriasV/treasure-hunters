// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CaptainClownNoseStats)
final captainClownNoseStatsProvider = CaptainClownNoseStatsProvider._();

final class CaptainClownNoseStatsProvider
    extends
        $NotifierProvider<CaptainClownNoseStats, CaptainClownNoseStatsState> {
  CaptainClownNoseStatsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'captainClownNoseStatsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$captainClownNoseStatsHash();

  @$internal
  @override
  CaptainClownNoseStats create() => CaptainClownNoseStats();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CaptainClownNoseStatsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CaptainClownNoseStatsState>(value),
    );
  }
}

String _$captainClownNoseStatsHash() =>
    r'bc106a5068930f99cf358cd7f78944292899f2bc';

abstract class _$CaptainClownNoseStats
    extends $Notifier<CaptainClownNoseStatsState> {
  CaptainClownNoseStatsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<CaptainClownNoseStatsState, CaptainClownNoseStatsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                CaptainClownNoseStatsState,
                CaptainClownNoseStatsState
              >,
              CaptainClownNoseStatsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(_captainClownNoseLife)
final captainClownNoseLifeProvider = _CaptainClownNoseLifeProvider._();

final class _CaptainClownNoseLifeProvider
    extends $FunctionalProvider<double, double, double>
    with $Provider<double> {
  _CaptainClownNoseLifeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'captainClownNoseLifeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_captainClownNoseLifeHash();

  @$internal
  @override
  $ProviderElement<double> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double create(Ref ref) {
    return _captainClownNoseLife(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$_captainClownNoseLifeHash() =>
    r'e3b799e8b180ecb76e2b052bf222cd5bb28130a7';

@ProviderFor(_captainClownNoseSpeedMultiplier)
final captainClownNoseSpeedMultiplierProvider =
    _CaptainClownNoseSpeedMultiplierProvider._();

final class _CaptainClownNoseSpeedMultiplierProvider
    extends $FunctionalProvider<double, double, double>
    with $Provider<double> {
  _CaptainClownNoseSpeedMultiplierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'captainClownNoseSpeedMultiplierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_captainClownNoseSpeedMultiplierHash();

  @$internal
  @override
  $ProviderElement<double> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double create(Ref ref) {
    return _captainClownNoseSpeedMultiplier(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$_captainClownNoseSpeedMultiplierHash() =>
    r'5c7f31d504e660e158c6c16be607842e9d8d11fe';
