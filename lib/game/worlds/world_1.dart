import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

class World1 extends LevelWorld {
  @override
  String get id => 'world_1';

  @override
  String get tmxPath => removeAssetPrefix(Assets.tiled.level1);

  @override
  String get bgmPath => Assets.audios.music.bg;

  @override
  LevelWorld clone() => World1();
}
