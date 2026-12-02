import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

class World2 extends LevelWorld {
  @override
  String get id => 'world_2';

  @override
  String get tmxPath => removeAssetPrefix(Assets.tiled.level2);

  @override
  String get bgmPath => Assets.audios.music.bg;

  @override
  LevelWorld clone() => World2();
}
