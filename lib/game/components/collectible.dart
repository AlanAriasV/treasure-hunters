import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum CollectibleState { idle, collected }

abstract class Collectible extends SpriteAnimationGroupComponent<CollectibleState>
    with HasGameReference<TreasureHuntersGame>, CollisionCallbacks, RiverpodMixin, GameAudioMixin {
  new({super.position, super.size});

  late RectangleHitbox hitbox;
  final Vector2 _dropVelocity = Vector2.zero();
  bool _isLaunched = false;
  double _pickupDelay = 0.0;
  List<CollisionBlock>? _cachedBlocks;

  List<CollisionBlock> get _collisionBlocks {
    if (_cachedBlocks != null && _cachedBlocks!.isNotEmpty) return _cachedBlocks!;

    final LevelWorld? world = parent is LevelWorld ? parent as LevelWorld : findParent<LevelWorld>();
    return _cachedBlocks = world?.collisionBlocks ?? <CollisionBlock>[];
  }

  bool get collectOnTouch => true;
  String get collectedSfx;
  RectangleHitbox createHitbox();
  ({SpriteAnimation collected, SpriteAnimation idle}) loadAnimations();
  void onCollect();

  void launch(Vector2 velocity, {double pickupDelay = 0.22}) {
    _dropVelocity.setFrom(velocity);
    _isLaunched = true;
    _pickupDelay = pickupDelay;
  }

  @protected
  @override
  List<String> get sfxPool => <String>[collectedSfx];

  @override
  void onLoad() {
    super.onLoad();

    hitbox = createHitbox();
    add(hitbox);

    final (:SpriteAnimation collected, :SpriteAnimation idle) = loadAnimations();
    animations = <CollectibleState, SpriteAnimation>{
      CollectibleState.collected: collected,
      CollectibleState.idle: idle,
    };
    current = CollectibleState.idle;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_pickupDelay > 0.0) _pickupDelay = (_pickupDelay - dt).clamp(0.0, double.infinity);

    if (!_isLaunched || current == CollectibleState.collected || !hitbox.isMounted) return;

    final double clampedDt = dt.clamp(0.0, 1 / 30);

    position.x += _dropVelocity.x * clampedDt;
    if (_dropVelocity.x != 0.0) {
      for (final CollisionBlock block in _collisionBlocks) {
        if (block.isPlatform) continue;

        final Rect blockRect = block.toAbsoluteRect();
        final Rect bodyRect = hitbox.toAbsoluteRect();
        if (bodyRect.overlaps(blockRect)) {
          if (_dropVelocity.x > 0.0) {
            position.x -= (bodyRect.right - blockRect.left);
          } else {
            position.x += (blockRect.right - bodyRect.left);
          }
          _dropVelocity.x *= -0.4;
          break;
        }
      }
    }

    _dropVelocity.y = (_dropVelocity.y + gravity * clampedDt).clamp(-double.infinity, terminalVelocity);
    position.y += _dropVelocity.y * clampedDt;

    for (final CollisionBlock block in _collisionBlocks) {
      final Rect blockRect = block.toAbsoluteRect();
      final Rect bodyRect = hitbox.toAbsoluteRect();
      if (!bodyRect.overlaps(blockRect)) continue;

      if (block.isPlatform) {
        if (_dropVelocity.y > 0.0 && (bodyRect.bottom - blockRect.top) <= (_dropVelocity.y * clampedDt).abs() + 6.0) {
          _landOnSurface(bodyRect.bottom - blockRect.top);
          break;
        }
      } else if (_dropVelocity.y > 0.0) {
        _landOnSurface(bodyRect.bottom - blockRect.top);
        break;
      } else if (_dropVelocity.y < 0.0) {
        position.y += (blockRect.bottom - bodyRect.top);
        _dropVelocity.y = 0.0;
        break;
      }
    }
  }

  void _landOnSurface(double penetration) {
    position.y -= penetration;
    if (_dropVelocity.y > 75.0) {
      _dropVelocity.y = -_dropVelocity.y * 0.28;
      _dropVelocity.x *= 0.6;
    } else {
      _dropVelocity.setZero();
      _isLaunched = false;
    }
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    if (!collectOnTouch || _pickupDelay > 0.0) return;
    if (other is CaptainClownNose) _collect();
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    if (collectOnTouch && _pickupDelay <= 0.0 && current != CollectibleState.collected && other is CaptainClownNose) {
      _collect();
    }
  }

  void _collect() {
    if (current == CollectibleState.collected) return;
    hitbox.collisionType = CollisionType.inactive;

    onCollect();
    playSfx(collectedSfx);

    current = CollectibleState.collected;
    animationTicker?.onComplete = removeFromParent;
  }
}
