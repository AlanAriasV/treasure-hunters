import 'package:flame_tiled/flame_tiled.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum TreasureType {
  chest,
  coin,
  diamond,
  map,
  skull;

  bool get isChest => this == chest;
  bool get isCoin => this == coin;
  bool get isDiamond => this == diamond;
  bool get isMap => this == map;
  bool get isSkull => this == skull;

  static TreasureType fromString(String val) => values.firstWhere(
    (TreasureType tt) => tt.name == val,
    orElse: () => throw EnumException(val, allowedValues: values.map((TreasureType tt) => tt.name).toList()),
  );
}

abstract class Treasure extends Collectible {
  new({super.position, super.size});

  factory Treasure.fromTiled(TiledObject object) {
    final String typeStr = object.properties.getValue<String>('type')!;
    final TreasureType type = TreasureType.fromString(typeStr);

    return switch (type) {
      TreasureType.chest => ChestTreasure(position: object.position, size: object.size),
      TreasureType.coin => CoinTreasure(name: object.name, position: object.position, size: object.size),
      TreasureType.diamond => DiamondTreasure(name: object.name, position: object.position, size: object.size),
      TreasureType.map => MapTreasure(position: object.position, size: object.size),
      TreasureType.skull => SkullTreasure(
        skullIndex: object.properties.getValue<int>('index') ?? 0,
        position: object.position,
        size: object.size,
      ),
    };
  }

  @override
  String get collectedSfx => Assets.audios.sfx.treasures.pickup.common;
}
