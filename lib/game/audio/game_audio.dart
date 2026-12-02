import 'dart:async';

import 'package:flame_audio/flame_audio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

part 'game_audio.g.dart';

@Riverpod(keepAlive: true)
class GameAudio extends _$GameAudio {
  String? _currentBgm;
  final Map<String, Future<void>> _pendingLoads = <String, Future<void>>{};
  final Map<String, AudioPool> _pools = <String, AudioPool>{};
  final Map<String, Future<AudioPool>> _pendingPools = <String, Future<AudioPool>>{};

  @override
  void build() {
    FlameAudio.updatePrefix('');
    unawaited(preloadSfxPools(Assets.audios.sfx.ui.values));

    ref.listen<int>(musicVolumeProvider, (_, int next) {
      FlameAudio.bgm.audioPlayer.setVolume((next / 100) * 0.25);
    });

    ref.onDispose(() {
      for (final AudioPool pool in _pools.values) {
        pool.dispose();
      }
      _pools.clear();
    });
  }

  Future<void> playBgm(String path, {bool restart = false}) async {
    if (_currentBgm == path && FlameAudio.bgm.isPlaying && !restart) return;

    await FlameAudio.bgm.initialize();

    final double volume = (ref.read(musicVolumeProvider) / 100) * 0.25;
    _currentBgm = path;

    await FlameAudio.bgm.play(path, volume: volume);
  }

  Future<void> stopBgm() async {
    _currentBgm = null;
    await FlameAudio.bgm.stop();
  }

  Future<void> pauseBgm() => FlameAudio.bgm.pause();

  Future<void> resumeBgm() => FlameAudio.bgm.resume();

  Future<List<AudioPool>> preloadSfxPools(Iterable<String> paths, {int minPlayers = 2, int maxPlayers = 4}) =>
      paths.map((String path) => preloadSfxPool(path, minPlayers: minPlayers, maxPlayers: maxPlayers)).wait;

  Future<AudioPool> preloadSfxPool(String path, {int minPlayers = 2, int maxPlayers = 4}) async {
    final AudioPool? existing = _pools[path];
    if (existing != null) return existing;

    final Future<AudioPool> poolFuture = _pendingPools[path] ??= () async {
      await _ensureLoaded(path);
      final AudioPool pool = await FlameAudio.createPool(path, minPlayers: minPlayers, maxPlayers: maxPlayers);
      _pools[path] = pool;
      return pool;
    }();

    try {
      return await poolFuture;
    } finally {
      _pendingPools.remove(path);
    }
  }

  Future<void> playSfx(String path) async {
    final int volume = ref.read(sfxVolumeProvider);
    if (volume <= 0) return;

    final AudioPool pool = await preloadSfxPool(path);
    await pool.start(volume: volume / 100);
  }

  Future<void> _ensureLoaded(String path) async {
    if (FlameAudio.audioCache.loadedFiles.containsKey(path)) return;

    final Future<void> loadFuture = _pendingLoads[path] ??= FlameAudio.audioCache.load(path);
    try {
      await loadFuture;
    } finally {
      _pendingLoads.remove(path);
    }
  }
}
