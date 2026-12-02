import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:flame_riverpod/flame_riverpod.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

class TreasureHuntersGame extends FlameGame<World>
    with HasKeyboardHandlerComponents<World>, HasCollisionDetection<Broadphase<ShapeHitbox>>, RiverpodGameMixin<World> {
  new({LevelWorld? initialWorld})
    : super(world: initialWorld ?? World1(), camera: CameraComponent.withFixedResolution(width: 640, height: 360));

  @override
  Future<void> onLoad() async {
    super.onLoad();

    await images.loadAllImages();

    camera.viewfinder.anchor = Anchor.center;
  }

  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (ref.read(isLevelCompletedProvider) || overlays.isActive(GameOver.overlayKey)) {
      return KeyEventResult.handled;
    }

    if (ActionKey.pause.isJustPressed(event)) {
      _toggleOverlay(PauseMenu.overlayKey);
      return KeyEventResult.handled;
    }

    if (ActionKey.inventory.isJustPressed(event)) {
      _toggleOverlay(Inventory.overlayKey);
      return KeyEventResult.handled;
    }

    return super.onKeyEvent(event, keysPressed);
  }

  Future<void> completeLevel() async {
    if (ref.read(isLevelCompletedProvider)) return;

    ref.read(levelSessionProvider.notifier).completeLevel();
    overlays.removeAll(<String>[PauseMenu.overlayKey, Inventory.overlayKey]);

    if (world case final LevelWorld currentWorld) currentWorld.setEntitiesToIdle();

    await Future<void>.delayed(const Duration(milliseconds: 650));

    if (!isMounted || !ref.read(isLevelCompletedProvider)) return;
    overlays.add(LevelComplete.overlayKey);
  }

  Future<void> restartLevel() async {
    if (world case final LevelWorld currentWorld) {
      overlays.removeAll(<String>[
        GameOver.overlayKey,
        LevelComplete.overlayKey,
        PauseMenu.overlayKey,
        Inventory.overlayKey,
      ]);
      ref.read(captainClownNoseStatsProvider.notifier).reset();
      camera.stop();
      final LevelWorld nextWorld = currentWorld.clone();
      world = nextWorld;
      resumeEngine();
      await nextWorld.loaded;
    }
  }

  Future<void> prepareExitToMenu() async {
    await ref.read(gameAudioProvider.notifier).stopBgm();
    ref.read(captainClownNoseStatsProvider.notifier).reset();
    ref.read(levelSessionProvider.notifier).reset();
  }

  void _toggleOverlay(String overlayKey) {
    final OverlayVisible notifier = ref.read(overlayVisibleProvider(overlayKey).notifier);

    if (paused) {
      notifier.close();
    } else {
      notifier.open();
      pauseEngine();
      overlays.add(overlayKey);
    }
  }
}
