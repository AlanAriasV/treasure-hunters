import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:flame/cache.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum PixelTextFont {
  small(
    glyphWidth: 5,
    glyphHeight: 6,
    spaceWidth: 3,
    alphabet: r"ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890-+*/=()#@!?.,:'$%",
  ),
  big(glyphWidth: 10, glyphHeight: 11, spaceWidth: 6, alphabet: 'ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890');

  const PixelTextFont({
    required this.glyphWidth,
    required this.glyphHeight,
    required this.spaceWidth,
    required this.alphabet,
  });

  final double glyphWidth;
  final double glyphHeight;
  final double spaceWidth;
  final String alphabet;

  String get assetPath => switch (this) {
    small => Assets.images.spritesheets.woodAndPaperUi.smallText.smallText.path,
    big => Assets.images.spritesheets.woodAndPaperUi.sprites.bigText.path,
  };
}

class PixelText extends StatelessWidget {
  const PixelText(
    this.text, {
    this.images,
    this.font = PixelTextFont.small,
    this.scale = 2.0,
    this.letterSpacing = 1.0,
    this.lineSpacing = 2.0,
    this.color,
    this.textAlign = TextAlign.left,
    super.key,
  });

  final String text;
  final Images? images;
  final PixelTextFont font;
  final double scale;
  final double letterSpacing;
  final double lineSpacing;
  final Color? color;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final ui.Image image = (images ?? PixelUiScope.of(context)).fromCache(removeAssetPrefix(font.assetPath));
    final List<String> lines = text.toUpperCase().split('\n');
    final double maxWidth = lines.fold(0, (double max, String line) => math.max(max, _measureLine(line)));
    final double totalHeight = lines.isEmpty
        ? 0
        : (lines.length * font.glyphHeight + (lines.length - 1) * lineSpacing) * scale;

    return SizedBox(
      width: maxWidth,
      height: totalHeight,
      child: CustomPaint(
        painter: _PixelTextPainter(
          lines: lines,
          image: image,
          font: font,
          scale: scale,
          letterSpacing: letterSpacing,
          lineSpacing: lineSpacing,
          color: color,
          textAlign: textAlign,
          maxWidth: maxWidth,
        ),
      ),
    );
  }

  double _measureLine(String line) {
    if (line.isEmpty) return 0;

    double width = 0;
    for (int i = 0; i < line.length; i++) {
      final String char = line[i];
      if (i > 0) width += letterSpacing;
      width += char == ' ' ? font.spaceWidth : font.glyphWidth;
    }
    return width * scale;
  }
}

class _PixelTextPainter extends CustomPainter {
  const _PixelTextPainter({
    required this.lines,
    required this.image,
    required this.font,
    required this.scale,
    required this.letterSpacing,
    required this.lineSpacing,
    required this.color,
    required this.textAlign,
    required this.maxWidth,
  });

  final List<String> lines;
  final ui.Image image;
  final PixelTextFont font;
  final double scale;
  final double letterSpacing;
  final double lineSpacing;
  final Color? color;
  final TextAlign textAlign;
  final double maxWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;

    if (color != null) {
      paint.colorFilter = ColorFilter.mode(color!, BlendMode.srcIn);
    }

    final double glyphW = font.glyphWidth * scale;
    final double glyphH = font.glyphHeight * scale;
    final double spaceW = font.spaceWidth * scale;
    final double spacing = letterSpacing * scale;
    final double lineStep = (font.glyphHeight + lineSpacing) * scale;

    for (int row = 0; row < lines.length; row++) {
      final String line = lines[row];
      final double lineW = _lineWidth(line, glyphW, spaceW, spacing);
      double x = switch (textAlign) {
        TextAlign.center => (maxWidth - lineW) / 2,
        TextAlign.right || TextAlign.end => maxWidth - lineW,
        _ => 0,
      };
      final double y = row * lineStep;

      for (int i = 0; i < line.length; i++) {
        final String char = line[i];
        if (char == ' ') {
          x += spaceW + spacing;
          continue;
        }

        final int index = font.alphabet.indexOf(char);
        if (index != -1) {
          final Rect src = Rect.fromLTWH(index * font.glyphWidth, 0, font.glyphWidth, font.glyphHeight).deflate(0.02);
          final Rect dst = Rect.fromLTWH(x, y, glyphW, glyphH);
          canvas.drawImageRect(image, src, dst, paint);
        }
        x += glyphW + spacing;
      }
    }
  }

  double _lineWidth(String line, double glyphW, double spaceW, double spacing) {
    if (line.isEmpty) return 0;

    double width = 0;
    for (int i = 0; i < line.length; i++) {
      if (i > 0) width += spacing;
      width += line[i] == ' ' ? spaceW : glyphW;
    }
    return width;
  }

  @override
  bool shouldRepaint(_PixelTextPainter old) =>
      old.image != image ||
      old.font != font ||
      old.scale != scale ||
      old.letterSpacing != letterSpacing ||
      old.lineSpacing != lineSpacing ||
      old.color != color ||
      old.textAlign != textAlign ||
      old.lines.join('\n') != lines.join('\n');
}
