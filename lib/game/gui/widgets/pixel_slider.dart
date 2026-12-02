import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:flame/cache.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum SliderDirection { horizontal, vertical }

class PixelSlider extends StatelessWidget {
  PixelSlider({
    required this.onLeftTap,
    required this.onRightTap,
    required this.onChanged,
    required this.value,
    this.images,
    this.railWidth = 250,
    this.scale = 4.0,
    this.limits = (min: 0, max: 100),
    super.key,
  }) : assert(limits.min < limits.max, 'limits.min (${limits.min}) must be less than limits.max (${limits.max})'),
       assert(
         value >= limits.min && value <= limits.max,
         'value ($value) must be between ${limits.min} and ${limits.max}',
       );

  final Images? images;
  final VoidCallback onLeftTap;
  final VoidCallback onRightTap;
  final ValueChanged<int> onChanged;
  final double railWidth;
  final double scale;
  final int value;
  final ({int min, int max}) limits;

  @override
  Widget build(BuildContext context) {
    final Images resolvedImages = images ?? PixelUiScope.of(context);

    return Row(
      spacing: 8,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        _PixelSliderButton.left(images: resolvedImages, onTap: onLeftTap, scale: scale),
        _PixelSliderRail(
          images: resolvedImages,
          width: railWidth,
          scale: scale,
          value: value,
          limits: limits,
          onChanged: onChanged,
        ),
        _PixelSliderButton.right(images: resolvedImages, onTap: onRightTap, scale: scale),
      ],
    );
  }
}

class _PixelSliderRail extends HookConsumerWidget {
  const _PixelSliderRail({
    required this.images,
    required this.width,
    required this.scale,
    required this.value,
    required this.limits,
    required this.onChanged,
  });

  final Images images;
  final double width;
  final double scale;
  final int value;
  final ({int min, int max}) limits;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ValueNotifier<bool> isDragging = useState(false);

    final ui.Image image = images.fromCache(
      removeAssetPrefix(Assets.images.spritesheets.woodAndPaperUi.sprites.sliders.path),
    );

    final Size thumbSize = UiSliderGrids.horizontalThumb.sourceSize * scale;
    final double thumbWidth = thumbSize.width;
    final double thumbHeight = thumbSize.height;
    final double usableWidth = width - thumbWidth;
    final double progress = (value - limits.min) / (limits.max - limits.min);

    void updateFromLocalX(double localDx) {
      final double nextProgress = ((localDx - thumbWidth / 2) / usableWidth).clamp(0.0, 1.0);
      final int nextValue = (limits.min + nextProgress * (limits.max - limits.min)).round();

      if (nextValue != value) onChanged(nextValue);
    }

    void finishDrag() {
      if (!isDragging.value) return;
      isDragging.value = false;
      unawaited(ref.read(gameAudioProvider.notifier).playSfx(Assets.audios.sfx.ui.sliderRelease));
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragDown: (DragDownDetails details) {
          isDragging.value = true;
          updateFromLocalX(details.localPosition.dx);
        },
        onHorizontalDragStart: (DragStartDetails details) => updateFromLocalX(details.localPosition.dx),
        onHorizontalDragUpdate: (DragUpdateDetails details) => updateFromLocalX(details.localPosition.dx),
        onHorizontalDragEnd: (_) => finishDrag(),
        onHorizontalDragCancel: finishDrag,
        child: SizedBox(
          width: width,
          height: thumbHeight,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: <Widget>[
              SliceBox(image: image, grid: UiSliderGrids.horizontalRail, width: width, scale: scale),
              Positioned(
                left: usableWidth * progress,
                child: AnimatedScale(
                  duration: Duration(milliseconds: isDragging.value ? 50 : 120),
                  curve: isDragging.value ? Curves.easeOut : Curves.easeOutBack,
                  scale: isDragging.value ? 0.9 : 1.0,
                  child: SliceBox(image: image, grid: UiSliderGrids.horizontalThumb, scale: scale),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PixelSliderButton extends StatelessWidget {
  const _PixelSliderButton._(this.grid, this.images, this.onTap, this.scale);

  factory _PixelSliderButton.left({required Images images, required VoidCallback onTap, required double scale}) =>
      _PixelSliderButton._(UiSliderGrids.leftButton, images, onTap, scale);

  factory _PixelSliderButton.right({required Images images, required VoidCallback onTap, required double scale}) =>
      _PixelSliderButton._(UiSliderGrids.rightButton, images, onTap, scale);

  final SliceGrid grid;
  final Images images;
  final VoidCallback onTap;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final ui.Image image = images.fromCache(
      removeAssetPrefix(Assets.images.spritesheets.woodAndPaperUi.sprites.sliders.path),
    );

    return Pressable(
      onTap: onTap,
      onHold: onTap,
      child: SliceBox(image: image, grid: grid, scale: scale),
    );
  }
}
