// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LevelSession)
final levelSessionProvider = LevelSessionProvider._();

final class LevelSessionProvider
    extends $NotifierProvider<LevelSession, LevelSessionState> {
  LevelSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'levelSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$levelSessionHash();

  @$internal
  @override
  LevelSession create() => LevelSession();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LevelSessionState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LevelSessionState>(value),
    );
  }
}

String _$levelSessionHash() => r'5b872df8c12f399cbd2376d689fd96f2aa14180e';

abstract class _$LevelSession extends $Notifier<LevelSessionState> {
  LevelSessionState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LevelSessionState, LevelSessionState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LevelSessionState, LevelSessionState>,
              LevelSessionState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(_collectedSkulls)
final collectedSkullsProvider = _CollectedSkullsProvider._();

final class _CollectedSkullsProvider
    extends $FunctionalProvider<Set<int>, Set<int>, Set<int>>
    with $Provider<Set<int>> {
  _CollectedSkullsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'collectedSkullsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_collectedSkullsHash();

  @$internal
  @override
  $ProviderElement<Set<int>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Set<int> create(Ref ref) {
    return _collectedSkulls(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<int>>(value),
    );
  }
}

String _$_collectedSkullsHash() => r'4e74e97d9635995126b4324620389e5f7d14dbda';

@ProviderFor(_coinsCount)
final coinsCountProvider = _CoinsCountProvider._();

final class _CoinsCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  _CoinsCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'coinsCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_coinsCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return _coinsCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$_coinsCountHash() => r'e038a6529e087ec249b44da8c909b1faf7d7d88c';

@ProviderFor(_diamondsCount)
final diamondsCountProvider = _DiamondsCountProvider._();

final class _DiamondsCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  _DiamondsCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'diamondsCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_diamondsCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return _diamondsCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$_diamondsCountHash() => r'd4c889e8a23db68e3312ff73a0281a4c2a49ee02';

@ProviderFor(_potionCount)
final potionCountProvider = _PotionCountFamily._();

final class _PotionCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  _PotionCountProvider._({
    required _PotionCountFamily super.from,
    required PotionType super.argument,
  }) : super(
         retry: null,
         name: r'potionCountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$_potionCountHash();

  @override
  String toString() {
    return r'potionCountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    final argument = this.argument as PotionType;
    return _potionCount(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is _PotionCountProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$_potionCountHash() => r'41d6e18f33006d62cc68f5c6bfcecb9bf42c9b57';

final class _PotionCountFamily extends $Family
    with $FunctionalFamilyOverride<int, PotionType> {
  _PotionCountFamily._()
    : super(
        retry: null,
        name: r'potionCountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  _PotionCountProvider call(PotionType type) =>
      _PotionCountProvider._(argument: type, from: this);

  @override
  String toString() => r'potionCountProvider';
}

@ProviderFor(_hasSword)
final hasSwordProvider = _HasSwordProvider._();

final class _HasSwordProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  _HasSwordProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hasSwordProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_hasSwordHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return _hasSword(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$_hasSwordHash() => r'04cd5e0df76803ddfccac8aabadf8d26533cd535';

@ProviderFor(_hasChestKey)
final hasChestKeyProvider = _HasChestKeyProvider._();

final class _HasChestKeyProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  _HasChestKeyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hasChestKeyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_hasChestKeyHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return _hasChestKey(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$_hasChestKeyHash() => r'53e92e3dd11ddef48de8a8626a0235c912906a12';

@ProviderFor(_isLevelCompleted)
final isLevelCompletedProvider = _IsLevelCompletedProvider._();

final class _IsLevelCompletedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  _IsLevelCompletedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isLevelCompletedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_isLevelCompletedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return _isLevelCompleted(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$_isLevelCompletedHash() => r'73ca25a3f8314bb0e8473bc5109ec39fb378f14e';
