import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:flame/cache.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum UiAnimatedSprite {
  bluePotion(frameCount: 7, frameSize: Size(13, 17)),
  greenPotion(frameCount: 7, frameSize: Size(13, 17)),
  redPotion(frameCount: 7, frameSize: Size(13, 17)),
  goldCoin(frameCount: 4, frameSize: Size(16, 16)),
  silverCoin(frameCount: 4, frameSize: Size(16, 16)),
  blueDiamond(frameCount: 4, frameSize: Size(24, 24)),
  greenDiamond(frameCount: 4, frameSize: Size(24, 24)),
  redDiamond(frameCount: 4, frameSize: Size(24, 24)),
  goldenSkull(frameCount: 8, frameSize: Size(24, 28)),
  chestKey(frameCount: 8, frameSize: Size(24, 24)),
  mapFragment(frameCount: 8, frameSize: Size(20, 20)),
  swordIdle(frameCount: 8, frameSize: Size(20, 20)),
  swordSpinning(frameCount: 4, frameSize: Size(20, 20));

  const UiAnimatedSprite({required this.frameCount, required this.frameSize});

  final int frameCount;
  final Size frameSize;

  String get assetPath => switch (this) {
    bluePotion => Assets.images.spritesheets.items.potions.blue.path,
    greenPotion => Assets.images.spritesheets.items.potions.green.path,
    redPotion => Assets.images.spritesheets.items.potions.red.path,
    goldCoin => Assets.images.spritesheets.treasures.coins.gold.path,
    silverCoin => Assets.images.spritesheets.treasures.coins.silver.path,
    blueDiamond => Assets.images.spritesheets.treasures.diamonds.blue.path,
    greenDiamond => Assets.images.spritesheets.treasures.diamonds.green.path,
    redDiamond => Assets.images.spritesheets.treasures.diamonds.red.path,
    goldenSkull => Assets.images.spritesheets.treasures.goldenSkull.idle.path,
    chestKey => Assets.images.spritesheets.items.chestKey.idle.path,
    mapFragment => Assets.images.spritesheets.treasures.map.idle.path,
    swordIdle => Assets.images.spritesheets.captainClownNose.sword.idle.path,
    swordSpinning => Assets.images.spritesheets.captainClownNose.sword.spinning.path,
  };
}

class PixelSpriteAnimation extends HookWidget {
  const PixelSpriteAnimation({
    required String assetPath,
    required int frameCount,
    required Size frameSize,
    this.stepTime = 0.1,
    this.scale = 3.0,
    this.loop = true,
    this.playing = true,
    this.initialFrame = 0,
    this.color,
    this.images,
    super.key,
  }) : _sprite = null,
       _assetPath = assetPath,
       _frameCount = frameCount,
       _frameSize = frameSize;

  const PixelSpriteAnimation.sprite(
    UiAnimatedSprite sprite, {
    this.stepTime = 0.1,
    this.scale = 3.0,
    this.loop = true,
    this.playing = true,
    this.initialFrame = 0,
    this.color,
    this.images,
    super.key,
  }) : _sprite = sprite,
       _assetPath = null,
       _frameCount = null,
       _frameSize = null;

  final UiAnimatedSprite? _sprite;
  final String? _assetPath;
  final int? _frameCount;
  final Size? _frameSize;
  final double stepTime;
  final double scale;
  final bool loop;
  final bool playing;
  final int initialFrame;
  final Color? color;
  final Images? images;

  @override
  Widget build(BuildContext context) {
    final String path = _sprite?.assetPath ?? _assetPath!;
    final int count = _sprite?.frameCount ?? _frameCount!;
    final Size size = _sprite?.frameSize ?? _frameSize!;
    final ui.Image image = (images ?? PixelUiScope.of(context)).fromCache(removeAssetPrefix(path));

    final Duration duration = Duration(milliseconds: (count * stepTime * 1000).round().clamp(1, 1 << 30));
    final AnimationController controller = useAnimationController(duration: duration, keys: <Object?>[duration]);

    useEffect(() {
      if (!playing || count <= 1) {
        controller.stop();
        controller.value = (initialFrame.clamp(0, count - 1)) / count;
        return null;
      }

      if (loop) {
        controller.repeat();
      } else {
        controller.forward(from: initialFrame.clamp(0, count - 1) / count);
      }
      return null;
    }, <Object?>[path, count, duration, loop, playing, initialFrame]);

    return SizedBox(
      width: size.width * scale,
      height: size.height * scale,
      child: CustomPaint(
        painter: _PixelSpriteAnimationPainter(
          animation: controller,
          image: image,
          frameCount: count,
          frameSize: size,
          color: color,
        ),
      ),
    );
  }
}

class _PixelSpriteAnimationPainter extends CustomPainter {
  _PixelSpriteAnimationPainter({
    required this.animation,
    required this.image,
    required this.frameCount,
    required this.frameSize,
    required this.color,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final ui.Image image;
  final int frameCount;
  final Size frameSize;
  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final int frameIndex = (animation.value * frameCount).floor().clamp(0, frameCount - 1);
    final Rect src = Rect.fromLTWH(frameIndex * frameSize.width, 0, frameSize.width, frameSize.height);
    final Rect dst = Offset.zero & size;

    final Paint paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    if (color != null) paint.colorFilter = ColorFilter.mode(color!, BlendMode.srcATop);

    canvas.drawImageRect(image, src, dst, paint);
  }

  @override
  bool shouldRepaint(_PixelSpriteAnimationPainter old) =>
      old.image != image || old.frameCount != frameCount || old.frameSize != frameSize || old.color != color;
}
