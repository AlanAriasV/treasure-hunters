import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

mixin GameAudioMixin on RiverpodMixin {
  @protected
  GameAudio get gameAudio => ref.read(gameAudioProvider.notifier);

  @protected
  Iterable<String> get sfxPool => const <String>[];

  @protected
  void playSfx(String path) => unawaited(gameAudio.playSfx(path));

  @protected
  void playBgm(String path, {bool restart = false}) => unawaited(gameAudio.playBgm(path, restart: restart));

  @override
  void onLoad() {
    super.onLoad();

    if (sfxPool.isNotEmpty) unawaited(gameAudio.preloadSfxPools(sfxPool));
  }
}
