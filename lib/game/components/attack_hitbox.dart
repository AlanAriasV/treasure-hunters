import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

typedef HitboxRect = ({Vector2 position, Vector2 size});

class AttackHitbox extends PositionComponent with CollisionCallbacks {
  AttackHitbox({required this.onHit});

  final void Function(PositionComponent target) onHit;
  final List<RectangleHitbox> _hitboxes = <RectangleHitbox>[];
  final Set<PositionComponent> _hitTargets = <PositionComponent>{};

  void activate({required Vector2 position, required Vector2 size}) =>
      activateMany(<HitboxRect>[(position: position, size: size)]);

  void activateMany(List<HitboxRect> rects) {
    _hitTargets.clear();

    while (_hitboxes.length < rects.length) {
      final RectangleHitbox hitbox = RectangleHitbox(
        position: Vector2.zero(),
        size: Vector2.zero(),
        collisionType: CollisionType.inactive,
      );
      _hitboxes.add(hitbox);
      add(hitbox);
    }

    for (int i = 0; i < _hitboxes.length; i++) {
      final RectangleHitbox hitbox = _hitboxes[i];
      if (i < rects.length) {
        final HitboxRect spec = rects[i];
        hitbox
          ..position = spec.position
          ..size = spec.size
          ..collisionType = CollisionType.active;
      } else {
        hitbox
          ..size = Vector2.zero()
          ..collisionType = CollisionType.inactive;
      }
    }
  }

  void deactivate() {
    for (final RectangleHitbox hitbox in _hitboxes) {
      hitbox
        ..collisionType = CollisionType.inactive
        ..size = Vector2.zero();
    }
    _hitTargets.clear();
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    if (other == parent || _hitTargets.contains(other)) return;

    _hitTargets.add(other);
    onHit(other);
  }
}
