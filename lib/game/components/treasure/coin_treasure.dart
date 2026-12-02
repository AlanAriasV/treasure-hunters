import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum CoinType {
  gold('gold-coin', 10),
  silver('silver-coin', 5);

  const new(this.name, this.value);

  final String name;
  final int value;

  bool get isGold => this == gold;
  bool get isSilver => this == silver;

  static CoinType fromString(String val) => values.firstWhere(
    (CoinType ct) => ct.name == val,
    orElse: () {
      final List<String> names = values.map((CoinType ct) => '"${ct.name}"').toList();
      String error = 'The value "$val" is not allowed, must be ';

      if (names.length == 1) throw '$error ${names.first}';

      final String last = names.removeLast();

      throw '$error ${'${names.join(', ')} or $last'}';
    },
  );
}

class CoinTreasure extends Treasure {
  new({required String name, super.position, super.size}) : type = CoinType.fromString(name);

  final CoinType type;

  @override
  RectangleHitbox createHitbox() => RectangleHitbox(
    collisionType: CollisionType.passive,
    size: Vector2.all(size.x * 0.75),
    position: Vector2.all(size.x * 0.15),
  );

  @override
  ({SpriteAnimation collected, SpriteAnimation idle}) loadAnimations() {
    final $AssetsImagesSpritesheetsTreasuresCoinsGen sprites = Assets.images.spritesheets.treasures.coins;

    final AssetGenImage coin = switch (type) {
      CoinType.gold => sprites.gold,
      CoinType.silver => sprites.silver,
    };
    final AssetGenImage effect = sprites.effects.pickup;

    final Vector2 textureSize = Vector2.all(16);

    return (
      collected: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(effect.path)),
        SpriteAnimationData.sequenced(amount: 3, stepTime: stepTime, textureSize: textureSize, loop: false),
      ),
      idle: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(coin.path)),
        SpriteAnimationData.sequenced(amount: 4, stepTime: stepTime, textureSize: textureSize, loop: true),
      ),
    );
  }

  @override
  void onCollect() {
    final LevelSession session = ref.read(levelSessionProvider.notifier);

    session.addCoins(type.value);
  }

  @override
  String get collectedSfx => Assets.audios.sfx.treasures.pickup.coin;
}
