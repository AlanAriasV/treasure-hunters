import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

class MapTreasure extends Treasure {
  MapTreasure({super.position, Vector2? size}) : super(size: size ?? Vector2.all(20));

  @override
  RectangleHitbox createHitbox() => RectangleHitbox(
    collisionType: CollisionType.passive,
    size: Vector2.all(size.x * 0.75),
    position: Vector2.all(size.x * 0.125),
  );

  @override
  ({SpriteAnimation collected, SpriteAnimation idle}) loadAnimations() {
    final $AssetsImagesSpritesheetsTreasuresMapGen sprites = Assets.images.spritesheets.treasures.map;
    final Vector2 textureSize = Vector2.all(20);

    return (
      collected: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(sprites.effects.pickup.path)),
        SpriteAnimationData.sequenced(amount: 3, stepTime: stepTime, textureSize: textureSize, loop: false),
      ),
      idle: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(sprites.idle.path)),
        SpriteAnimationData.sequenced(amount: 8, stepTime: stepTime, textureSize: textureSize),
      ),
    );
  }

  @override
  void onCollect() {
    unawaited(game.completeLevel());
  }

  @override
  String get collectedSfx => Assets.audios.sfx.treasures.pickup.goldSkull;
}
