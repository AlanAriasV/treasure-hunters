import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:treasure_hunters/core/core.dart';

import 'package:treasure_hunters/game/game.dart';

class LifeBar extends ConsumerWidget {
  const new(this.game, {super.key});

  final TreasureHuntersGame game;
  static const String overlayKey = 'LifeBar';
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double life = ref.watch(captainClownNoseLifeProvider);

    final ui.Image bigBarsImage = game.images.fromCache(
      removeAssetPrefix(Assets.images.spritesheets.woodAndPaperUi.lifeBars.bigBars.path),
    );
    final ui.Image colorsImage = game.images.fromCache(
      removeAssetPrefix(Assets.images.spritesheets.woodAndPaperUi.lifeBars.colors.path),
    );

    const double scale = 5.0;

    return Padding(
      padding: const EdgeInsets.all(32),
      child: SliceBox(
        image: bigBarsImage,
        grid: UiBarGrids.bigLifeV1,
        scale: scale,
        padding: const EdgeInsets.fromLTRB(17 * scale, 7 * scale, 4 * scale, 8 * scale),
        width: 400,
        child: Align(
          alignment: Alignment.centerLeft,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) => SliceBox(
              image: colorsImage,
              grid: UiBarColorGrids.red,
              scale: scale,
              height: 2,
              width: (constraints.maxWidth / CaptainClownNoseStatsState.maxLife) * life,
            ),
          ),
        ),
      ),
    );
  }
}
