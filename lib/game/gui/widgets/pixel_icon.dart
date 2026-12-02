import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:flame/cache.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum UiIcon {
  arrowLeft,
  arrowRight,
  arrowDown,
  arrowUp,
  close,
  check,
  info,
  grid,
  play,
  pause,
  skipForward,
  circle,
  volumeOff,
  volumeOn,
  home,
  trophy,
  dollar,
  cart,
  gamepad,
  skull,
  chat,
  hourglass,
  potion,
  search,
  tree,
}

class PixelIcon extends StatelessWidget {
  const PixelIcon(this.icon, {this.images, this.scale = 3.0, this.color, super.key});

  static const double iconWidth = 8;
  static const double iconHeight = 6;

  final UiIcon icon;
  final Images? images;
  final double scale;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ui.Image image = (images ?? PixelUiScope.of(context)).fromCache(
      removeAssetPrefix(Assets.images.spritesheets.woodAndPaperUi.smallText.smallIcons.path),
    );

    return SizedBox(
      width: iconWidth * scale,
      height: iconHeight * scale,
      child: CustomPaint(
        painter: _PixelIconPainter(icon: icon, image: image, scale: scale, color: color),
      ),
    );
  }
}

class _PixelIconPainter extends CustomPainter {
  const _PixelIconPainter({required this.icon, required this.image, required this.scale, required this.color});

  final UiIcon icon;
  final ui.Image image;
  final double scale;
  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;

    if (color != null) {
      paint.colorFilter = ColorFilter.mode(color!, BlendMode.srcIn);
    }

    final Rect src = Rect.fromLTWH(
      icon.index * PixelIcon.iconWidth,
      0,
      PixelIcon.iconWidth,
      PixelIcon.iconHeight,
    ).deflate(0.02);
    final Rect dst = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawImageRect(image, src, dst, paint);
  }

  @override
  bool shouldRepaint(_PixelIconPainter old) =>
      old.icon != icon || old.image != image || old.scale != scale || old.color != color;
}
