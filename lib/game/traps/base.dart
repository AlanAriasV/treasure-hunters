import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';

import 'package:treasure_hunters/game/game.dart';

enum TrapType {
  totem,
  spikes,
  seashell,
  cannon;

  bool get isTotem => this == totem;
  bool get isSpikes => this == spikes;
  bool get isSeashell => this == seashell;
  bool get isCannon => this == cannon;

  static TrapType fromString(String val) => values.firstWhere(
    (TrapType tt) => tt.name == val,
    orElse: () {
      final List<String> names = values.map((TrapType tt) => '"${tt.name}"').toList();
      final String last = names.removeLast();
      throw 'The value "$val" is not allowed, must be ${names.join(', ')} or $last';
    },
  );
}

mixin Trap on PositionComponent, HasGameReference<TreasureHuntersGame> {
  static const double defaultActivationMargin = 16.0;

  bool isPeacefulIdle = false;

  void enterIdleMode() {
    isPeacefulIdle = true;
  }

  double get activationMargin => defaultActivationMargin;

  Rect get activeWorldArea => game.camera.visibleWorldRect.inflate(activationMargin);

  bool get isWithinActiveArea => activeWorldArea.overlaps(toAbsoluteRect());

  static Trap fromTiled(TiledObject object) {
    final TrapType type = TrapType.fromString(object.name);

    return switch (type) {
      TrapType.cannon => Cannon.fromTiled(object),
      TrapType.seashell => Seashell.fromTiled(object),
      TrapType.totem => Totem.fromTiled(object),
      TrapType.spikes => Spikes.fromTiled(object),
    };
  }
}
