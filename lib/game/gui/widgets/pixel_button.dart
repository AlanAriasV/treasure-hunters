import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:flame/cache.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum ButtonColor { green, yellow }

class PixelButton extends StatelessWidget {
  const PixelButton._(
    this.color, {
    required this.grid,
    required this.onTap,
    required this.child,
    required this.scale,
    this.images,
    super.key,
  });

  factory PixelButton.icon(
    ButtonColor color, {
    required PixelIcon icon,
    required VoidCallback? onTap,
    double scale = 4.0,
    EdgeInsets padding = EdgeInsets.zero,
    Images? images,
    Key? key,
  }) => PixelButton._(
    color,
    grid: UiButtonGrids.grid1x1,
    images: images,
    onTap: onTap,
    scale: scale,
    key: key,
    child: Center(
      child: Padding(padding: padding, child: icon),
    ),
  );

  factory PixelButton.text(
    ButtonColor color, {
    required PixelText text,
    required VoidCallback? onTap,
    double scale = 4.0,
    EdgeInsets padding = EdgeInsets.zero,
    Images? images,
    PixelIcon? icon,
    Key? key,
  }) => PixelButton._(
    color,
    grid: UiButtonGrids.grid3x1,
    images: images,
    onTap: onTap,
    scale: scale,
    key: key,
    child: Padding(
      padding: const EdgeInsets.only(left: 15.0, right: 18.0).add(padding),
      child: Row(spacing: 8, mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[?icon, text]),
    ),
  );

  final ButtonColor color;
  final SliceGrid grid;
  final Images? images;
  final VoidCallback? onTap;
  final Widget child;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final ui.Image image = (images ?? PixelUiScope.of(context)).fromCache(
      removeAssetPrefix(switch (color) {
        ButtonColor.green => Assets.images.spritesheets.woodAndPaperUi.sprites.greenButton.path,
        ButtonColor.yellow => Assets.images.spritesheets.woodAndPaperUi.sprites.yellowButton.path,
      }),
    );

    return Pressable(
      onTap: onTap,
      child: SliceBox(
        image: image,
        grid: grid,
        scale: scale,
        padding: const EdgeInsets.only(bottom: 8.0),
        child: child,
      ),
    );
  }
}
