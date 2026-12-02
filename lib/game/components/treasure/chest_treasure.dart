import 'package:flutter/services.dart';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

class ChestTreasure extends Treasure with KeyboardHandler {
  ChestTreasure({super.position, Vector2? size}) : super(size: size ?? Vector2.all(32));

  late final ControllerKeyTooltip interactionTooltip = ControllerKeyTooltip(
    actionKey: ActionKey.interaction,
    position: Vector2(size.x / 2, -6),
    isVisible: false,
  );

  CaptainClownNose? _playerInRange;

  bool get _isLocked => current == CollectibleState.idle;
  bool get _canUnlock => _isLocked && _playerInRange != null && ref.read(hasChestKeyProvider);

  @override
  bool get collectOnTouch => false;

  @override
  String get collectedSfx => Assets.audios.sfx.treasures.pickup.diamonds2;

  @override
  RectangleHitbox createHitbox() => RectangleHitbox(
    collisionType: CollisionType.passive,
    size: Vector2(size.x, size.y * 0.8),
    position: Vector2(0, size.y * 0.2),
  );

  @override
  ({SpriteAnimation collected, SpriteAnimation idle}) loadAnimations() {
    final $AssetsImagesSpritesheetsTreasuresChestGen sprites = Assets.images.spritesheets.treasures.chest;
    final Vector2 textureSize = Vector2.all(32);

    return (
      collected: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(sprites.unlocked.path)),
        SpriteAnimationData.sequenced(amount: 8, stepTime: 0.08, textureSize: textureSize, loop: false),
      ),
      idle: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(sprites.idle.path)),
        SpriteAnimationData.sequenced(amount: 1, stepTime: stepTime, textureSize: textureSize, loop: false),
      ),
    );
  }

  @override
  void onLoad() {
    super.onLoad();

    add(interactionTooltip);

    animationTickers?[CollectibleState.collected]?.onFrame = (int index) {
      if (index == 2) {
        _spawnPadlockDebris();
      } else if (index == 5) {
        _spawnGoalMap();
      }
    };
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is CaptainClownNose) {
      _playerInRange = other;
      interactionTooltip.isVisible = _canUnlock;
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    if (other is CaptainClownNose) {
      _playerInRange = other;
      interactionTooltip.isVisible = _canUnlock;
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);

    if (other == _playerInRange) {
      _playerInRange = null;
      interactionTooltip.isVisible = false;
    }
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (!game.paused && ActionKey.interaction.isJustPressed(event) && _canUnlock) {
      _unlock();
      return false;
    }

    return super.onKeyEvent(event, keysPressed);
  }

  @override
  void onCollect() {}

  void _unlock() {
    ref.read(levelSessionProvider.notifier).hasChestKey = false;
    interactionTooltip.isVisible = false;
    hitbox.collisionType = CollisionType.inactive;
    playSfx(collectedSfx);
    current = CollectibleState.collected;
  }

  void _spawnPadlockDebris() {
    final Component? container = parent;
    if (container == null) return;

    Debris.spawn(
      parent: container,
      images: game.images,
      imagePath: Assets.images.spritesheets.treasures.chest.padlock.path,
      position: Vector2(position.x + size.x / 2, position.y + size.y * 0.6),
      textureSize: Vector2.all(32),
      startFrame: 0,
      lifetime: 0.6,
      priority: priority + 1,
      impulses: const <DebrisImpulse>[(vx: 45, vy: -145, angularSpeed: 6.0)],
    );
  }

  void _spawnGoalMap() {
    final Component? container = parent;
    if (container == null) return;

    final MapTreasure map = MapTreasure(position: Vector2(position.x + (size.x - 20) / 2, position.y + 4))
      ..priority = priority + 1;
    map.launch(Vector2(0, -185), pickupDelay: 0.35);
    container.add(map);
  }
}
