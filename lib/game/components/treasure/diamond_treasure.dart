import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum DiamondType {
  blue('blue-diamond', 1),
  green('green-diamond', 5),
  red('red-diamond', 10);

  const new(this.name, this.value);

  final String name;
  final int value;

  bool get isBlue => this == blue;
  bool get isGreen => this == green;
  bool get isRed => this == red;

  static DiamondType fromString(String val) => values.firstWhere(
    (DiamondType dt) => dt.name == val,
    orElse: () {
      final List<String> names = values.map((DiamondType dt) => '"${dt.name}"').toList();
      String error = 'The value "$val" is not allowed, must be ';

      if (names.length == 1) throw '$error ${names.first}';

      final String last = names.removeLast();

      throw '$error ${'${names.join(', ')} or $last'}';
    },
  );
}

class DiamondTreasure extends Treasure {
  new({required String name, super.position, super.size}) : type = DiamondType.fromString(name);

  final DiamondType type;

  @override
  RectangleHitbox createHitbox() => RectangleHitbox(
    collisionType: CollisionType.passive,
    size: Vector2.all(size.x * 0.6),
    position: Vector2.all(size.x * 0.2),
  );

  @override
  ({SpriteAnimation collected, SpriteAnimation idle}) loadAnimations() {
    final $AssetsImagesSpritesheetsTreasuresDiamondsGen sprites = Assets.images.spritesheets.treasures.diamonds;

    final AssetGenImage diamond = switch (type) {
      DiamondType.blue => sprites.blue,
      DiamondType.green => sprites.green,
      DiamondType.red => sprites.red,
    };
    final AssetGenImage effect = sprites.effects.pickup;

    final Vector2 textureSize = Vector2.all(24);

    return (
      collected: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(effect.path)),
        SpriteAnimationData.sequenced(amount: 4, stepTime: stepTime, textureSize: textureSize, loop: false),
      ),
      idle: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(diamond.path)),
        SpriteAnimationData.sequenced(amount: 4, stepTime: stepTime, textureSize: textureSize, loop: true),
      ),
    );
  }

  @override
  void onCollect() {
    final LevelSession session = ref.read(levelSessionProvider.notifier);

    session.addDiamonds(type.value);
  }

  @override
  String get collectedSfx => switch (type) {
    DiamondType.green || DiamondType.blue => Assets.audios.sfx.treasures.pickup.diamonds,
    DiamondType.red => Assets.audios.sfx.treasures.pickup.diamonds2,
  };
}
