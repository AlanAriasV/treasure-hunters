import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:flame/cache.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

abstract final class PixelKeyCapRenderer {
  static const double artHeight = 15.0;
  static const double minArtWidth = 15.0;
  static const double horizontalArtPadding = 5.0;
  static const double textTopArtY = 3.0;
  static const double letterSpacing = 1.0;

  static const Color outlineColor = Color(0xFF3B2820);
  static const Color highlightColor = Color(0xFFFFF6E5);
  static const Color faceColor = Color(0xFFF4E4C8);
  static const Color innerShadeColor = Color(0xFFD9BE9B);
  static const Color skirtLightColor = Color(0xFFA87C5F);
  static const Color skirtDarkColor = Color(0xFF7A5642);

  static double measureTextArtWidth(String label) {
    final String upper = label.toUpperCase();
    if (upper.isEmpty) return 0;

    final PixelTextFont font = PixelTextFont.small;
    double width = 0;
    for (int i = 0; i < upper.length; i++) {
      if (i > 0) width += letterSpacing;
      width += upper[i] == ' ' ? font.spaceWidth : font.glyphWidth;
    }
    return width;
  }

  static double measureArtWidth(String label) =>
      math.max(minArtWidth, measureTextArtWidth(label) + horizontalArtPadding * 2);

  static Size measure(String label, {double scale = 3.0}) => Size(measureArtWidth(label) * scale, artHeight * scale);

  static void paint({
    required Canvas canvas,
    required String label,
    required ui.Image fontImage,
    double scale = 3.0,
    Offset offset = Offset.zero,
  }) {
    final String upper = label.toUpperCase();
    final double w = measureArtWidth(upper);
    final double px = scale;

    final Paint fillPaint = Paint()..isAntiAlias = false;

    void rect(double x, double y, double width, double height, Color color) {
      if (width <= 0 || height <= 0) return;
      fillPaint.color = color;
      canvas.drawRect(Rect.fromLTWH(offset.dx + x * px, offset.dy + y * px, width * px, height * px), fillPaint);
    }

    // Outer pixel-art border with 2px stepped corners.
    rect(2, 0, w - 4, 1, outlineColor);
    rect(1, 1, 1, 1, outlineColor);
    rect(w - 2, 1, 1, 1, outlineColor);
    rect(0, 2, 1, 11, outlineColor);
    rect(w - 1, 2, 1, 11, outlineColor);
    rect(1, 13, 1, 1, outlineColor);
    rect(w - 2, 13, 1, 1, outlineColor);
    rect(2, 14, w - 4, 1, outlineColor);

    // Top and left bright highlight bevel.
    rect(2, 1, w - 4, 1, highlightColor);
    rect(1, 2, 1, 8, highlightColor);

    // Main cream key face.
    rect(2, 2, w - 4, 8, faceColor);

    // Right and bottom inner face shading.
    rect(w - 2, 2, 1, 8, innerShadeColor);
    rect(1, 10, w - 2, 1, innerShadeColor);

    // 3D bottom keycap skirt.
    rect(1, 11, w - 3, 1, skirtLightColor);
    rect(w - 2, 11, 1, 1, skirtDarkColor);
    rect(1, 12, 1, 1, skirtLightColor);
    rect(2, 12, w - 3, 1, skirtDarkColor);
    rect(2, 13, w - 4, 1, skirtDarkColor);

    // Centered pixel glyphs from smallText.png tinted to match the outline.
    final PixelTextFont font = PixelTextFont.small;
    final double textArtW = measureTextArtWidth(upper);
    double cursorX = (w - textArtW) / 2;

    final Paint glyphPaint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false
      ..colorFilter = const ColorFilter.mode(outlineColor, BlendMode.srcIn);

    for (int i = 0; i < upper.length; i++) {
      final String char = upper[i];
      if (char == ' ') {
        cursorX += font.spaceWidth + letterSpacing;
        continue;
      }

      final int index = font.alphabet.indexOf(char);
      if (index != -1) {
        final Rect src = Rect.fromLTWH(index * font.glyphWidth, 0, font.glyphWidth, font.glyphHeight).deflate(0.02);
        final Rect dst = Rect.fromLTWH(
          offset.dx + cursorX * px,
          offset.dy + textTopArtY * px,
          font.glyphWidth * px,
          font.glyphHeight * px,
        );
        canvas.drawImageRect(fontImage, src, dst, glyphPaint);
      }
      cursorX += font.glyphWidth + letterSpacing;
    }
  }
}

class PixelKeyCap extends StatelessWidget {
  const PixelKeyCap(this.label, {this.scale = 3.0, this.images, super.key});

  PixelKeyCap.action(ActionKey action, {this.scale = 3.0, this.images, super.key}) : label = action.label;

  final String label;
  final double scale;
  final Images? images;

  @override
  Widget build(BuildContext context) {
    final ui.Image fontImage = (images ?? PixelUiScope.of(context)).fromCache(
      removeAssetPrefix(PixelTextFont.small.assetPath),
    );
    final Size size = PixelKeyCapRenderer.measure(label, scale: scale);

    return SizedBox.fromSize(
      size: size,
      child: CustomPaint(
        painter: _PixelKeyCapPainter(label: label, fontImage: fontImage, scale: scale),
      ),
    );
  }
}

class _PixelKeyCapPainter extends CustomPainter {
  const _PixelKeyCapPainter({required this.label, required this.fontImage, required this.scale});

  final String label;
  final ui.Image fontImage;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    PixelKeyCapRenderer.paint(canvas: canvas, label: label, fontImage: fontImage, scale: scale);
  }

  @override
  bool shouldRepaint(_PixelKeyCapPainter old) =>
      old.label != label || old.fontImage != fontImage || old.scale != scale;
}
