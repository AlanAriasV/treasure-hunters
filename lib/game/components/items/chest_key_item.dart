import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

class ChestKeyItem extends Item {
  new({super.position, super.size});

  @override
  RectangleHitbox createHitbox() => RectangleHitbox(
    collisionType: CollisionType.passive,
    size: Vector2(8, 15),
    position: size / 2,
    anchor: Anchor.center,
  );

  @override
  ({SpriteAnimation collected, SpriteAnimation idle}) loadAnimations() {
    final $AssetsImagesSpritesheetsItemsChestKeyGen sprites = Assets.images.spritesheets.items.chestKey;

    final AssetGenImage idle = sprites.idle;
    final AssetGenImage effect = sprites.effects.pickup;

    final Vector2 textureSize = Vector2.all(24);

    return (
      collected: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(effect.path)),
        SpriteAnimationData.sequenced(amount: 4, stepTime: stepTime, textureSize: textureSize, loop: false),
      ),
      idle: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(idle.path)),
        SpriteAnimationData.sequenced(amount: 8, stepTime: stepTime, textureSize: textureSize, loop: true),
      ),
    );
  }

  @override
  void onCollect() => ref.read(levelSessionProvider.notifier).hasChestKey = true;
}
