import 'dart:math' as math;

import 'package:flutter/material.dart';

abstract final class IrisTransition {
  static final GlobalKey<IrisTransitionOverlayState> _key = GlobalKey<IrisTransitionOverlayState>();

  static Widget wrap(Widget child) => IrisTransitionOverlay(key: _key, child: child);

  static Future<void> run(
    Future<void> Function() action, {
    Duration closeDuration = const Duration(milliseconds: 420),
    Duration openDuration = const Duration(milliseconds: 420),
    Duration holdDuration = const Duration(milliseconds: 90),
  }) async {
    final IrisTransitionOverlayState? state = _key.currentState;
    if (state == null) {
      await action();
      return;
    }

    await state.run(action, closeDuration: closeDuration, openDuration: openDuration, holdDuration: holdDuration);
  }
}

class IrisTransitionOverlay extends StatefulWidget {
  const IrisTransitionOverlay({required this.child, super.key});

  final Widget child;

  @override
  State<IrisTransitionOverlay> createState() => IrisTransitionOverlayState();
}

class IrisTransitionOverlayState extends State<IrisTransitionOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  bool _isTransitioning = false;

  Future<void> run(
    Future<void> Function() action, {
    required Duration closeDuration,
    required Duration openDuration,
    required Duration holdDuration,
  }) async {
    if (_isTransitioning) return;

    setState(() => _isTransitioning = true);

    try {
      _controller.duration = closeDuration;
      await _controller.animateTo(1.0, curve: Curves.easeInCubic);

      await action();

      if (holdDuration > Duration.zero) await Future<void>.delayed(holdDuration);

      if (mounted) {
        _controller.duration = openDuration;
        await _controller.animateTo(0.0, curve: Curves.easeOutCubic);
      }
    } finally {
      if (mounted) setState(() => _isTransitioning = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: <Widget>[
      widget.child,
      if (_isTransitioning)
        AbsorbPointer(
          child: CustomPaint(painter: _IrisWipePainter(animation: _controller)),
        ),
    ],
  );
}

class _IrisWipePainter extends CustomPainter {
  _IrisWipePainter({required this.animation}) : super(repaint: animation);

  final Animation<double> animation;

  static final Paint _paint = Paint()
    ..color = const Color(0xFF000000)
    ..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    final double progress = animation.value.clamp(0.0, 1.0);
    if (progress <= 0.0) return;

    final Offset center = size.center(Offset.zero);
    final double maxRadius = math.sqrt(center.dx * center.dx + center.dy * center.dy) + 2.0;
    final double radius = maxRadius * (1.0 - progress);

    final Path path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);

    if (radius > 0.0) path.addOval(Rect.fromCircle(center: center, radius: radius));

    canvas.drawPath(path, _paint);
  }

  @override
  bool shouldRepaint(_IrisWipePainter oldDelegate) => false;
}
