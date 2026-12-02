import 'package:flame/collisions.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

mixin JumpMixin on PhysicsMixin {
  int get maxJumps => 2;
  late int remainingJumps = maxJumps;
  bool isDropping = false;
  double _dropTimer = 0.0;

  @override
  bool get isDroppingThroughPlatforms => isDropping;

  @override
  void updatePhysics({required double dt, required double horizontalMovement, required ShapeHitbox hitbox}) {
    if (isDropping) {
      _dropTimer -= dt;
      if (_dropTimer <= 0) isDropping = false;
    }

    super.updatePhysics(dt: dt, horizontalMovement: horizontalMovement, hitbox: hitbox);

    if (isOnGround) remainingJumps = maxJumps;
  }

  bool jump({double strength = 1.0}) {
    if (remainingJumps <= 0) return false;

    velocity.y = -jumpForce * strength;
    remainingJumps--;
    isOnGround = false;

    return true;
  }

  void bounce({double strength = 1.0}) {
    velocity.y = -jumpForce * strength;
    isOnGround = false;
  }

  void dropDown() {
    if (!isOnGround || !isOnPlatform) return;

    isDropping = true;
    _dropTimer = 0.2;
    isOnGround = false;
    isOnPlatform = false;
    position.y += 2;
  }
}
