import 'dart:ui';

import 'package:flame/cache.dart';
import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';

typedef DebrisImpulse = ({double vx, double vy, double angularSpeed});

class Debris extends SpriteComponent {
  new({
    required super.sprite,
    required super.position,
    required super.size,
    required this.velocity,
    required this.angularSpeed,
    this.lifetime = 0.7,
    super.priority,
  }) : super(anchor: Anchor.center);

  static const List<DebrisImpulse> _defaultImpulses = <DebrisImpulse>[
    (vx: -70, vy: -120, angularSpeed: -5.0),
    (vx: 70, vy: -120, angularSpeed: 5.0),
    (vx: 0, vy: -150, angularSpeed: 3.5),
    (vx: -40, vy: -140, angularSpeed: -3.5),
  ];

  static void spawn({
    required Component parent,
    required Images images,
    required String imagePath,
    required Vector2 position,
    required Vector2 textureSize,
    int startFrame = 1,
    double lifetime = 0.7,
    List<DebrisImpulse>? impulses,
    int? priority,
  }) {
    final Image image = images.fromCache(removeAssetPrefix(imagePath));
    final int pieceCount = (image.width ~/ textureSize.x.toInt()) - startFrame;
    if (pieceCount <= 0) return;

    final List<DebrisImpulse> usedImpulses = impulses ?? _defaultImpulses;

    for (int i = 0; i < pieceCount; i++) {
      final DebrisImpulse impulse = usedImpulses[i % usedImpulses.length];
      parent.add(
        Debris(
          sprite: Sprite(image, srcPosition: Vector2(textureSize.x * (startFrame + i), 0), srcSize: textureSize),
          position: position.clone(),
          size: textureSize,
          velocity: Vector2(impulse.vx, impulse.vy),
          angularSpeed: impulse.angularSpeed,
          lifetime: lifetime,
          priority: priority,
        ),
      );
    }
  }

  final Vector2 velocity;
  final double angularSpeed;
  final double lifetime;
  double _elapsed = 0.0;

  @override
  void update(double dt) {
    super.update(dt);

    final double clampedDt = dt.clamp(0.0, 1 / 30);
    _elapsed += clampedDt;
    if (_elapsed >= lifetime) {
      removeFromParent();
      return;
    }

    velocity.y += gravity * clampedDt;
    position += velocity * clampedDt;
    angle += angularSpeed * clampedDt;
    opacity = (1.0 - _elapsed / lifetime).clamp(0.0, 1.0);
  }
}
