import 'package:flame_tiled/flame_tiled.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum ItemType {
  potion('potion'),
  chestKey('chest-key');

  const new(this.tiledName);

  final String tiledName;

  static ItemType fromTiled(String val) => values.firstWhere(
    (ItemType it) => it.tiledName == val,
    orElse: () => throw EnumException(val, allowedValues: values.map((ItemType it) => it.tiledName).toList()),
  );
}

abstract class Item extends Collectible {
  new({super.position, super.size});

  factory Item.fromTiled(TiledObject object) {
    final String typeStr = object.properties.getValue<String>('type')!;
    final ItemType type = ItemType.fromTiled(typeStr);

    return switch (type) {
      ItemType.potion => PotionItem(name: object.name, position: object.position, size: object.size),
      ItemType.chestKey => ChestKeyItem(position: object.position, size: object.size),
    };
  }

  @override
  String get collectedSfx => Assets.audios.sfx.items.pickup.common;
}
