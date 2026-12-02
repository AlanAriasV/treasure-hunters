import 'package:flutter/material.dart';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

class CollisionBlock extends PositionComponent {
  CollisionBlock({required super.position, required super.size, this.isPlatform = false});

  final bool isPlatform;

  @override
  void onLoad() {
    super.onLoad();

    debugColor = Colors.red;

    final RectangleHitbox hitbox = RectangleHitbox(collisionType: CollisionType.passive);
    hitbox.debugColor = Colors.transparent;

    add(hitbox);
  }
}
