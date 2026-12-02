import 'dart:ui' as ui;

import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

class ControllerKeyTooltip extends PositionComponent with HasGameReference<TreasureHuntersGame>, HasVisibility {
  new({required this.actionKey, required super.position, this.keyScale = 1.0, bool isVisible = true})
    : super(anchor: Anchor.center) {
    final ui.Size measured = PixelKeyCapRenderer.measure(actionKey.label, scale: keyScale);
    size.setValues(measured.width, measured.height);
    this.isVisible = isVisible;
  }

  final ActionKey actionKey;
  final double keyScale;

  late final ui.Image _fontImage;

  @override
  void onLoad() {
    super.onLoad();

    _fontImage = game.images.fromCache(removeAssetPrefix(PixelTextFont.small.assetPath));
  }

  @override
  void onMount() {
    super.onMount();

    _syncHorizontalOrientation();
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isVisible) _syncHorizontalOrientation();
  }

  @override
  void render(ui.Canvas canvas) {
    super.render(canvas);

    PixelKeyCapRenderer.paint(canvas: canvas, label: actionKey.label, fontImage: _fontImage, scale: keyScale);
  }

  void _syncHorizontalOrientation() {
    if (absoluteScale.x.isNegative) flipHorizontally();
  }
}
