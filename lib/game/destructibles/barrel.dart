import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

class Barrel extends Destructible {
  Barrel({required super.tier, required super.position, super.customLootCount}) : super(size: Vector2(26, 30));

  @override
  int get minLootCount => 5;

  @override
  int get maxLootCount => 7;

  @override
  DestructibleSprites get sprites {
    final $AssetsImagesSpritesheetsDestructiblesBarrelGen barrel = Assets.images.spritesheets.destructibles.barrel;
    return switch (tier) {
      DestructibleTier.iron => (idle: barrel.iron.idle, hit: barrel.iron.hit, destroyed: barrel.iron.destroyed),
      DestructibleTier.gold => (idle: barrel.gold.idle, hit: barrel.gold.hit, destroyed: barrel.gold.destroyed),
      DestructibleTier.ruby => (idle: barrel.ruby.idle, hit: barrel.ruby.hit, destroyed: barrel.ruby.destroyed),
    };
  }

  @override
  RectangleHitbox createHitbox() =>
      RectangleHitbox(position: Vector2(2, 1), size: Vector2(22, 28), collisionType: CollisionType.passive);
}
