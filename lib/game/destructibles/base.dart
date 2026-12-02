import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

enum DestructibleType {
  barrel,
  box;

  bool get isBarrel => this == barrel;
  bool get isBox => this == box;

  static DestructibleType fromString(String val) {
    final String normalized = val.trim().toLowerCase();
    return values.firstWhere(
      (DestructibleType dt) => dt.name == normalized,
      orElse: () {
        final List<String> names = values.map((DestructibleType dt) => '"${dt.name}"').toList();
        final String last = names.removeLast();
        throw 'The value "$val" is not allowed, must be ${names.join(', ')} or $last';
      },
    );
  }
}

enum DestructibleState { idle, hit, destroyed }

typedef DestructibleSprites = ({AssetGenImage idle, AssetGenImage hit, AssetGenImage destroyed});

abstract class Destructible extends SpriteAnimationGroupComponent<DestructibleState>
    with HasGameReference<TreasureHuntersGame>, RiverpodMixin, GameAudioMixin, CollisionCallbacks, DamageableMixin {
  Destructible({required Vector2 position, required this.tier, required super.size, this.customLootCount})
    : super(anchor: Anchor.bottomCenter, position: position..y += 2);

  static final math.Random _rng = math.Random();

  final DestructibleTier tier;
  final int? customLootCount;
  late final RectangleHitbox hitbox;

  $AssetsAudiosSfxTrapsTotemGen get _sfx => Assets.audios.sfx.traps.totem;

  @protected
  @override
  List<String> get sfxPool => <String>[_sfx.hit, _sfx.destroyed];

  @override
  double get maxHealth => switch (tier) {
    DestructibleTier.iron => 2.0,
    DestructibleTier.gold => 3.0,
    DestructibleTier.ruby => 4.0,
  };

  int get minLootCount;
  int get maxLootCount;
  DestructibleSprites get sprites;
  RectangleHitbox createHitbox();

  static Destructible fromTiled(TiledObject object) {
    final ({DestructibleType type, DestructibleTier? nameTier}) parsed = _parseObjectName(object.name);
    final String? tierProp = object.properties.getValue<String>('tier') ?? object.properties.getValue<String>('rarity');
    final DestructibleTier resolvedTier = tierProp != null
        ? DestructibleTier.fromString(tierProp, rng: _rng)
        : (parsed.nameTier ?? DestructibleTier.iron);

    final Vector2 spawnPos = Vector2(object.position.x + object.size.x / 2, object.position.y + object.size.y);
    final int? lootCount = object.properties.getValue<int>('lootCount');

    return switch (parsed.type) {
      DestructibleType.barrel => Barrel(tier: resolvedTier, position: spawnPos, customLootCount: lootCount),
      DestructibleType.box => Box(tier: resolvedTier, position: spawnPos, customLootCount: lootCount),
    };
  }

  static ({DestructibleType type, DestructibleTier? nameTier}) _parseObjectName(String rawName) {
    final String normalized = rawName.trim().toLowerCase();
    for (final DestructibleTier tier in DestructibleTier.values) {
      final String prefix = '${tier.name}-';
      if (normalized.startsWith(prefix)) {
        return (type: DestructibleType.fromString(normalized.substring(prefix.length)), nameTier: tier);
      }
    }
    return (type: DestructibleType.fromString(normalized), nameTier: null);
  }

  @override
  void onLoad() {
    super.onLoad();

    _loadAnimations();
    _configAnimationTickers();
    hitbox = createHitbox();
    add(hitbox);
  }

  @override
  void onDamaged(double amount) {
    if (current == DestructibleState.hit) {
      animationTicker?.reset();
    } else {
      current = DestructibleState.hit;
    }
    playSfx(_sfx.hit);
  }

  @override
  void onDeath() {
    hitbox.collisionType = CollisionType.inactive;
    current = DestructibleState.destroyed;
    playSfx(_sfx.destroyed);
  }

  void _loadAnimations() {
    SpriteAnimation anim(AssetGenImage image, int amount, {double stepTime = 0.07}) => SpriteAnimation.fromFrameData(
      game.images.fromCache(removeAssetPrefix(image.path)),
      SpriteAnimationData.sequenced(amount: amount, stepTime: stepTime, textureSize: size, loop: false),
    );

    animations = <DestructibleState, SpriteAnimation>{
      DestructibleState.idle: anim(sprites.idle, 1, stepTime: stepTime),
      DestructibleState.hit: anim(sprites.hit, 4),
      DestructibleState.destroyed: anim(sprites.destroyed, 1),
    };

    current = DestructibleState.idle;
  }

  void _configAnimationTickers() {
    animationTickers?[DestructibleState.hit]?.onComplete = () {
      if (!isDead) current = DestructibleState.idle;
    };

    animationTickers?[DestructibleState.destroyed]?.onComplete = _shatter;
  }

  void _shatter() {
    final Component? container = parent;
    final Vector2 centerPos = Vector2(position.x, position.y - size.y / 2);

    if (container != null) {
      Debris.spawn(
        parent: container,
        images: game.images,
        imagePath: sprites.destroyed.path,
        position: centerPos,
        textureSize: size,
        lifetime: 0.55,
        priority: priority,
      );

      final int dropCount = customLootCount ?? (minLootCount + _rng.nextInt(maxLootCount - minLootCount + 1));
      final List<LootKind> drops = DestructibleLootTable.rollDrops(tier: tier, count: dropCount, random: _rng);

      for (int i = 0; i < drops.length; i++) {
        final Treasure treasure = DestructibleLootTable.createTreasure(drops[i], centerPosition: centerPos)
          ..priority = priority;
        final double spreadRatio = drops.length == 1 ? 0.0 : (i / (drops.length - 1)) * 2.0 - 1.0;
        final double vx = spreadRatio * 80.0 + (_rng.nextDouble() - 0.5) * 24.0;
        final double vy = -(165.0 + _rng.nextDouble() * 60.0);

        treasure.launch(Vector2(vx, vy));
        container.add(treasure);
      }
    }

    removeFromParent();
  }
}
