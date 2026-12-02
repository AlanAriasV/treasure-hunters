import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/foundation.dart';
import 'package:treasure_hunters/core/core.dart';

import 'package:treasure_hunters/game/game.dart';

enum _DialogueState { entry, exit }

class Dialogue extends SpriteAnimationGroupComponent<_DialogueState> with HasGameReference<TreasureHuntersGame> {
  Dialogue._({required this._path, this.onComplete, double? showDuration, Anchor? anchor, super.position})
    : showDuration = showDuration ?? 1.0,
      super(anchor: anchor ?? Anchor.bottomCenter, size: Vector2(14, 12));

  factory Dialogue.dead({double? showDuration, VoidCallback? onComplete, Vector2? position, Anchor? anchor}) =>
      Dialogue._(
        path: removeAssetPrefix(Assets.images.spritesheets.dialogues.dead.path),
        showDuration: showDuration,
        onComplete: onComplete,
        position: position,
        anchor: anchor,
      );
  factory Dialogue.exclamation({double? showDuration, VoidCallback? onComplete, Vector2? position, Anchor? anchor}) =>
      Dialogue._(
        path: removeAssetPrefix(Assets.images.spritesheets.dialogues.exclamation.path),
        showDuration: showDuration,
        onComplete: onComplete,
        position: position,
        anchor: anchor,
      );
  factory Dialogue.interrogation({double? showDuration, VoidCallback? onComplete, Vector2? position, Anchor? anchor}) =>
      Dialogue._(
        path: removeAssetPrefix(Assets.images.spritesheets.dialogues.interrogation.path),
        showDuration: showDuration,
        onComplete: onComplete,
        position: position,
        anchor: anchor,
      );

  final String _path;
  final double showDuration;
  final VoidCallback? onComplete;

  @override
  void onLoad() {
    super.onLoad();

    _loadAnimations();
    _configAnimationTickers();
  }

  @override
  void onMount() {
    super.onMount();

    _syncHorizontalFlip();
  }

  @override
  void update(double dt) {
    super.update(dt);

    _syncHorizontalFlip();
  }

  void _loadAnimations() {
    final ui.Image image = game.images.fromCache(_path);

    final SpriteSheet sheet = SpriteSheet(image: image, srcSize: size);

    animations = <_DialogueState, SpriteAnimation>{
      _DialogueState.entry: sheet.createAnimation(row: 0, stepTime: stepTime, loop: false),
      _DialogueState.exit: sheet.createAnimation(row: 1, stepTime: stepTime, loop: false),
    };

    current = _DialogueState.entry;
  }

  void _configAnimationTickers() {
    animationTickers?[_DialogueState.entry]?.onComplete = _setTimer;
    animationTickers?[_DialogueState.exit]?.onComplete = () {
      onComplete?.call();
      removeFromParent();
    };
  }

  void _setTimer() =>
      add(TimerComponent(period: showDuration, onTick: () => current = _DialogueState.exit, removeOnFinish: true));

  void _syncHorizontalFlip() {
    final Component? p = parent;
    if (p is! PositionComponent) return;

    if (isFlippedHorizontally != p.isFlippedHorizontally) flipHorizontallyAroundCenter();
  }
}
