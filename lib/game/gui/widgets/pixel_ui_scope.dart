import 'package:flutter/widgets.dart';

import 'package:flame/cache.dart';

class PixelUiScope extends InheritedWidget {
  const PixelUiScope({required this.images, required super.child, super.key});

  final Images images;

  static Images of(BuildContext context) {
    final PixelUiScope? scope = context.dependOnInheritedWidgetOfExactType<PixelUiScope>();
    assert(scope != null, 'No PixelUiScope found in context. Wrap your overlay with PixelUiScope or pass images.');
    return scope!.images;
  }

  @override
  bool updateShouldNotify(PixelUiScope oldWidget) => oldWidget.images != images;
}
