import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

class Box extends Destructible {
  Box({required super.tier, required super.position, super.customLootCount}) : super(size: Vector2(28, 22));

  @override
  int get minLootCount => 3;

  @override
  int get maxLootCount => 4;

  @override
  DestructibleSprites get sprites {
    final $AssetsImagesSpritesheetsDestructiblesBoxGen box = Assets.images.spritesheets.destructibles.box;
    return switch (tier) {
      DestructibleTier.iron => (idle: box.iron.idle, hit: box.iron.hit, destroyed: box.iron.destroyed),
      DestructibleTier.gold => (idle: box.gold.idle, hit: box.gold.hit, destroyed: box.gold.destroyed),
      DestructibleTier.ruby => (idle: box.ruby.idle, hit: box.ruby.hit, destroyed: box.ruby.destroyed),
    };
  }

  @override
  RectangleHitbox createHitbox() =>
      RectangleHitbox(position: Vector2(1, 1), size: Vector2(26, 20), collisionType: CollisionType.passive);
}
