import 'package:treasure_hunters/game/game.dart';

class GameLevel {
  const GameLevel({
    required this.id,
    required this.number,
    required this.codeLabel,
    required this.title,
    required this.icon,
    required this.emblem,
    required this.createWorld,
  });

  final String id;
  final int number;
  final String codeLabel;
  final String title;
  final UiIcon icon;
  final UiAnimatedSprite emblem;
  final LevelWorld Function() createWorld;
}

abstract final class GameLevels {
  static const GameLevel level1 = GameLevel(
    id: 'world_1',
    number: 1,
    codeLabel: 'world 1-1',
    title: 'cannon cliffs',
    icon: UiIcon.tree,
    emblem: UiAnimatedSprite.blueDiamond,
    createWorld: World1.new,
  );

  static const GameLevel level2 = GameLevel(
    id: 'world_2',
    number: 2,
    codeLabel: 'world 1-2',
    title: 'smugglers grotto',
    icon: UiIcon.skull,
    emblem: UiAnimatedSprite.greenDiamond,
    createWorld: World2.new,
  );

  static final List<GameLevel> all = <GameLevel>[level1, level2];

  static GameLevel get defaultLevel => level1;

  static GameLevel byId(String? id) => all.firstWhere((GameLevel level) => level.id == id, orElse: () => defaultLevel);
}
