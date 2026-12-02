import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

class SkullTreasure extends Treasure {
  new({required this.skullIndex, super.position, super.size});

  final int skullIndex;

  @override
  void onLoad() {
    super.onLoad();

    final LevelSessionState session = ref.read(levelSessionProvider);

    if (session.alreadyUnlockedSkulls.contains(skullIndex)) opacity = 0.4;
  }

  @override
  RectangleHitbox createHitbox() => RectangleHitbox(
    collisionType: CollisionType.passive,
    size: Vector2(size.x * 0.8, size.y * 0.6),
    position: Vector2(size.x * 0.125, size.y * 0.4),
  );

  @override
  ({SpriteAnimation collected, SpriteAnimation idle}) loadAnimations() {
    final $AssetsImagesSpritesheetsTreasuresGoldenSkullGen sprites = Assets.images.spritesheets.treasures.goldenSkull;

    final AssetGenImage skull = sprites.idle;
    final AssetGenImage effect = sprites.effects.pickup;

    final Vector2 textureSize = Vector2(24, 28);

    return (
      collected: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(effect.path)),
        SpriteAnimationData.sequenced(amount: 5, stepTime: stepTime, textureSize: textureSize, loop: false),
      ),
      idle: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(skull.path)),
        SpriteAnimationData.sequenced(amount: 8, stepTime: stepTime, textureSize: textureSize, loop: true),
      ),
    );
  }

  @override
  void onCollect() {
    final LevelSession session = ref.read(levelSessionProvider.notifier);

    session.collectSkull(skullIndex);
  }

  @override
  String get collectedSfx => Assets.audios.sfx.treasures.pickup.goldSkull;
}
