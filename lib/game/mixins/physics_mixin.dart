import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

mixin PhysicsMixin on PositionComponent {
  final Vector2 velocity = Vector2.zero();
  bool isOnGround = false;
  bool isOnPlatform = false;
  bool hitWall = false;

  double get movementSpeed => moveSpeed;
  bool get isDroppingThroughPlatforms => false;

  List<CollisionBlock>? _cachedBlocks;

  List<CollisionBlock> get collisionBlocks {
    if (_cachedBlocks != null && _cachedBlocks!.isNotEmpty) return _cachedBlocks!;

    final LevelWorld? world = (parent is LevelWorld) ? (parent as LevelWorld) : findParent<LevelWorld>();
    return _cachedBlocks = world?.collisionBlocks ?? <CollisionBlock>[];
  }

  void updatePhysics({required double dt, required double horizontalMovement, required ShapeHitbox hitbox}) {
    final double clampedDt = dt.clamp(0.0, 1 / 30);

    velocity.x = horizontalMovement * movementSpeed;
    position.x += velocity.x * clampedDt;
    _checkHorizontalCollisions(hitbox);

    velocity.y += gravity * clampedDt;
    if (velocity.y > terminalVelocity) velocity.y = terminalVelocity;
    position.y += velocity.y * clampedDt;
    _checkVerticalCollisions(hitbox, clampedDt);
  }

  void _checkHorizontalCollisions(ShapeHitbox hitbox) {
    hitWall = false;
    if (velocity.x == 0) return;

    for (final CollisionBlock block in collisionBlocks) {
      if (block.isPlatform) continue;

      final Rect blockRect = block.toAbsoluteRect();
      final Rect bodyRect = hitbox.toAbsoluteRect();

      if (bodyRect.overlaps(blockRect)) {
        if (velocity.x > 0) {
          position.x -= (bodyRect.right - blockRect.left);
          velocity.x = 0;
          hitWall = true;
          break;
        } else if (velocity.x < 0) {
          position.x += (blockRect.right - bodyRect.left);
          velocity.x = 0;
          hitWall = true;
          break;
        }
      }
    }
  }

  void _checkVerticalCollisions(ShapeHitbox hitbox, double dt) {
    isOnGround = false;
    isOnPlatform = false;

    for (final CollisionBlock block in collisionBlocks) {
      final Rect blockRect = block.toAbsoluteRect();
      final Rect bodyRect = hitbox.toAbsoluteRect();

      if (block.isPlatform) {
        if (isDroppingThroughPlatforms) continue;

        if (velocity.y > 0 && bodyRect.overlaps(blockRect)) {
          if ((bodyRect.bottom - blockRect.top) <= (velocity.y * dt).abs() + 6) {
            position.y -= (bodyRect.bottom - blockRect.top);
            velocity.y = 0;
            isOnGround = true;
            isOnPlatform = true;
            break;
          }
        }
      } else {
        if (bodyRect.overlaps(blockRect)) {
          if (velocity.y > 0) {
            position.y -= (bodyRect.bottom - blockRect.top);
            velocity.y = 0;
            isOnGround = true;
            break;
          } else if (velocity.y < 0) {
            position.y += (blockRect.bottom - bodyRect.top);
            velocity.y = 0;
            break;
          }
        }
      }
    }
  }
}
