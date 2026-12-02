import 'package:flutter/material.dart';

import 'package:flame/game.dart';
import 'package:flame_riverpod/flame_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'package:treasure_hunters/game/game.dart';

class GameScreen extends HookWidget {
  const GameScreen({this.levelId, super.key});

  final String? levelId;

  @override
  Widget build(BuildContext context) {
    final TreasureHuntersGame game = useMemoized(
      () => TreasureHuntersGame(initialWorld: GameLevels.byId(levelId).createWorld()),
      <Object?>[levelId],
    );
    final GlobalKey<RiverpodAwareGameWidgetState<TreasureHuntersGame>> gameWidgetKey = useMemoized(
      GlobalKey<RiverpodAwareGameWidgetState<TreasureHuntersGame>>.new,
    );

    return Scaffold(
      body: RiverpodAwareGameWidget<TreasureHuntersGame>(
        key: gameWidgetKey,
        game: game,
        overlayBuilderMap: <String, OverlayWidgetBuilder<TreasureHuntersGame>>{
          GameOver.overlayKey: (BuildContext context, TreasureHuntersGame game) => GameOver(game),
          Inventory.overlayKey: (BuildContext context, TreasureHuntersGame game) => Inventory(game),
          LevelComplete.overlayKey: (BuildContext context, TreasureHuntersGame game) => LevelComplete(game),
          LifeBar.overlayKey: (BuildContext context, TreasureHuntersGame game) => LifeBar(game),
          PauseMenu.overlayKey: (BuildContext context, TreasureHuntersGame game) => PauseMenu(game),
        },
      ),
    );
  }
}
