import 'dart:ui';

import 'package:flame/components.dart';

class EnemyVanishEffect extends PositionComponent {
  EnemyVanishEffect({
    required this.sprite,
    required this.spriteSize,
    required this.localPivot,
    required super.position,
    this.isFlipped = false,
    this.spawnParticles = true,
    super.priority,
  });

  static const double _flashDuration = 0.08;
  static const double _collapseDuration = 0.26;
  static const double _particleDuration = 0.16;
  static const double _collapseEnd = _flashDuration + _collapseDuration;

  static const List<({double dx, double dy, double distance})> _particles =
      <({double dx, double dy, double distance})>[
        (dx: 1.0, dy: 0.0, distance: 10.0),
        (dx: 0.5, dy: -0.866, distance: 11.5),
        (dx: -0.5, dy: -0.866, distance: 9.5),
        (dx: -1.0, dy: 0.0, distance: 10.5),
        (dx: -0.5, dy: 0.866, distance: 9.0),
        (dx: 0.5, dy: 0.866, distance: 11.0),
      ];

  final Sprite sprite;
  final Vector2 spriteSize;
  final Vector2 localPivot;
  final bool isFlipped;
  final bool spawnParticles;

  final Paint _silhouettePaint = Paint()
    ..colorFilter = const ColorFilter.mode(Color(0xFFFFFFFF), BlendMode.srcATop)
    ..filterQuality = FilterQuality.none
    ..isAntiAlias = false;

  final Paint _particlePaint = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..isAntiAlias = false;

  double _elapsed = 0.0;

  double get _totalDuration => spawnParticles ? _collapseEnd + _particleDuration : _collapseEnd;

  @override
  void update(double dt) {
    super.update(dt);

    _elapsed += dt;
    if (_elapsed >= _totalDuration) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (_elapsed < _collapseEnd) {
      final double t = _elapsed <= _flashDuration
          ? 0.0
          : ((_elapsed - _flashDuration) / _collapseDuration).clamp(0.0, 1.0);
      final double scale = 1.0 - t * t;

      if (scale > 0.0) {
        canvas.save();
        if (isFlipped) canvas.scale(-1.0, 1.0);
        canvas.scale(scale, scale);
        sprite.render(
          canvas,
          position: Vector2(-localPivot.x, -localPivot.y),
          size: spriteSize,
          overridePaint: _silhouettePaint,
        );
        canvas.restore();
      }

      if (t >= 0.72) {
        final double dotSize = t < 0.88 ? 3.0 : 2.0;
        final double half = dotSize / 2.0;
        _particlePaint.color = const Color(0xFFFFFFFF);
        canvas.drawRect(Rect.fromLTWH(-half, -half, dotSize, dotSize), _particlePaint);
      }
      return;
    }

    if (!spawnParticles) return;

    final double pt = ((_elapsed - _collapseEnd) / _particleDuration).clamp(0.0, 1.0);
    final double eased = 1.0 - (1.0 - pt) * (1.0 - pt);
    final int alpha = ((1.0 - pt) * 255.0).round().clamp(0, 255);
    if (alpha <= 0) return;

    final double dotSize = pt < 0.5 ? 2.0 : 1.0;
    final double half = dotSize / 2.0;
    _particlePaint.color = Color.fromARGB(alpha, 255, 255, 255);

    for (final ({double dx, double dy, double distance}) particle in _particles) {
      final double px = particle.dx * particle.distance * eased - half;
      final double py = particle.dy * particle.distance * eased - half;
      canvas.drawRect(Rect.fromLTWH(px, py, dotSize, dotSize), _particlePaint);
    }
  }
}
