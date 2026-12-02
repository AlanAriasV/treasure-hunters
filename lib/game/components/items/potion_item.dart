import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum PotionType {
  healing('healing-potion', 25),
  majorHealing('major-healing-potion', 50),
  speed('speed-potion', 1.25);

  const new(this.tiledName, this.value);

  final String tiledName;
  final double value;

  bool get isHealing => this == healing;
  bool get isSpeed => this == speed;
  bool get isMajorHealing => this == majorHealing;

  static PotionType fromTiled(String val) => values.firstWhere(
    (PotionType pt) => pt.tiledName == val,
    orElse: () => throw EnumException(val, allowedValues: values.map((PotionType pt) => pt.tiledName).toList()),
  );
}

class PotionItem extends Item {
  new({required String name, super.position, super.size}) : type = PotionType.fromTiled(name);

  final PotionType type;

  @override
  RectangleHitbox createHitbox() => RectangleHitbox(collisionType: CollisionType.passive);

  @override
  ({SpriteAnimation collected, SpriteAnimation idle}) loadAnimations() {
    final $AssetsImagesSpritesheetsItemsPotionsGen sprites = Assets.images.spritesheets.items.potions;

    final AssetGenImage potion = switch (type) {
      PotionType.healing => sprites.red,
      PotionType.majorHealing => sprites.green,
      PotionType.speed => sprites.blue,
    };
    final AssetGenImage effect = sprites.effects.pickup;

    return (
      collected: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(effect.path)),
        SpriteAnimationData.sequenced(amount: 4, stepTime: stepTime, textureSize: Vector2(16, 39), loop: false),
      ),
      idle: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(potion.path)),
        SpriteAnimationData.sequenced(amount: 7, stepTime: stepTime, textureSize: Vector2(13, 17), loop: true),
      ),
    );
  }

  @override
  void onCollect() {
    position.y = y - (39 - size.y) / 2;
    size = Vector2(16, 39);

    ref.read(levelSessionProvider.notifier).addPotion(type, 1);
  }
}
