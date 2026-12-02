import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

mixin ProjectileMixin on PositionComponent {
  double get speed => 180.0;
  double get gravity => 0.0;
  double get flatFlightDuration => 0.0;
  bool get isDestructible => true;
  bool get isProjectileActive => true;

  double _projectileVelocityY = 0.0;
  double _flightElapsed = 0.0;

  void destroyProjectile() {}

  void updateProjectileMovement(double dt, HorizontalDirection direction, {bool checkBottom = false}) {
    if (!isProjectileActive) return;

    final double clampedDt = dt.clamp(0.0, 1 / 30);
    if (gravity != 0.0) {
      _flightElapsed += clampedDt;
      if (_flightElapsed > flatFlightDuration) {
        _projectileVelocityY += gravity * clampedDt;
      }
      position.y += _projectileVelocityY * clampedDt;
    }

    position.x += direction.value * speed * clampedDt;

    if (isOutOfLevelBounds(checkBottom: checkBottom)) removeFromParent();
  }

  bool isOutOfLevelBounds({bool checkBottom = false}) {
    final LevelWorld? world = parent is LevelWorld ? parent as LevelWorld : findParent<LevelWorld>();
    if (world == null) return false;

    final Vector2 worldPos = absolutePosition;
    final Vector2 bounds = world.mapSize;
    return worldPos.x < -size.x || worldPos.x > bounds.x + size.x || (checkBottom && worldPos.y - size.y > bounds.y);
  }
}
