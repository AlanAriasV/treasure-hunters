import 'package:flame/components.dart';
import 'package:flame_riverpod/flame_riverpod.dart';

import 'package:treasure_hunters/game/game.dart';

mixin RiverpodMixin on Component, HasGameReference<TreasureHuntersGame> {
  ComponentRef get ref => game.ref;
}
