import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:flame/cache.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum PixelPanelStyle {
  greenBoard,
  inventory,
  smallTopBanner,
  yellowBoard,
  yellowPaper;

  String get assetPath => switch (this) {
    greenBoard => Assets.images.spritesheets.woodAndPaperUi.sprites.greenBoard.path,
    inventory => Assets.images.spritesheets.woodAndPaperUi.sprites.inventory.path,
    smallTopBanner => Assets.images.spritesheets.woodAndPaperUi.sprites.smallBanner.path,
    yellowBoard => Assets.images.spritesheets.woodAndPaperUi.sprites.yellowBoard.path,
    yellowPaper => Assets.images.spritesheets.woodAndPaperUi.sprites.yellowPaper.path,
  };

  SliceGrid get grid => switch (this) {
    greenBoard || yellowBoard => UiPanelGrids.board3x3,
    inventory => UiPanelGrids.inventory3x3,
    smallTopBanner => UiPanelGrids.smallTopBanner,
    yellowPaper => UiPanelGrids.paper3x3,
  };
}

class PixelPanel extends StatelessWidget {
  const PixelPanel({
    required this.style,
    this.grid,
    this.images,
    this.scale = 3.0,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    this.child,
    super.key,
  });

  const PixelPanel.greenBoard({
    this.grid,
    this.images,
    this.scale = 3.0,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    this.child,
    super.key,
  }) : style = PixelPanelStyle.greenBoard;

  const PixelPanel.inventory({
    this.grid,
    this.images,
    this.scale = 3.0,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    this.child,
    super.key,
  }) : style = PixelPanelStyle.inventory;

  const PixelPanel.smallTopBanner({
    this.grid,
    this.images,
    this.scale = 3.0,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    this.child,
    super.key,
  }) : style = PixelPanelStyle.smallTopBanner;

  const PixelPanel.yellowBoard({
    this.grid,
    this.images,
    this.scale = 3.0,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    this.child,
    super.key,
  }) : style = PixelPanelStyle.yellowBoard;

  const PixelPanel.yellowPaper({
    this.grid,
    this.images,
    this.scale = 3.0,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    this.child,
    super.key,
  }) : style = PixelPanelStyle.yellowPaper;

  final PixelPanelStyle style;
  final SliceGrid? grid;
  final Images? images;
  final double scale;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final ui.Image image = (images ?? PixelUiScope.of(context)).fromCache(removeAssetPrefix(style.assetPath));

    return SliceBox(
      image: image,
      grid: grid ?? style.grid,
      scale: scale,
      width: width,
      height: height,
      padding: padding,
      child: child,
    );
  }
}
