import 'dart:math' as math;

import 'package:flame/components.dart';

import 'package:treasure_hunters/game/game.dart';

enum DestructibleTier {
  iron,
  gold,
  ruby;

  static final math.Random _rng = math.Random();

  bool get isIron => this == iron;
  bool get isGold => this == gold;
  bool get isRuby => this == ruby;

  static DestructibleTier fromString(String val, {math.Random? rng}) {
    final String normalized = val.trim().toLowerCase();
    if (normalized == 'random') return random(rng);

    return values.firstWhere(
      (DestructibleTier tier) => tier.name == normalized,
      orElse: () {
        final List<String> names = <String>[
          ...values.map((DestructibleTier t) => '"${t.name}"'),
          '"random"',
        ];
        final String last = names.removeLast();
        throw 'The value "$val" is not allowed, must be ${names.join(', ')} or $last';
      },
    );
  }

  static DestructibleTier random([math.Random? rng]) {
    final int roll = (rng ?? _rng).nextInt(100);
    if (roll < 65) return iron;
    if (roll < 90) return gold;
    return ruby;
  }
}

enum LootKind { silverCoin, goldCoin, blueDiamond, greenDiamond, redDiamond }

class DestructibleLootTable {
  DestructibleLootTable._();

  static final math.Random _rng = math.Random();

  static const Map<DestructibleTier, List<({LootKind kind, int weight})>> _tables =
      <DestructibleTier, List<({LootKind kind, int weight})>>{
        DestructibleTier.iron: <({LootKind kind, int weight})>[
          (kind: LootKind.silverCoin, weight: 65),
          (kind: LootKind.goldCoin, weight: 27),
          (kind: LootKind.blueDiamond, weight: 8),
        ],
        DestructibleTier.gold: <({LootKind kind, int weight})>[
          (kind: LootKind.silverCoin, weight: 25),
          (kind: LootKind.goldCoin, weight: 45),
          (kind: LootKind.blueDiamond, weight: 20),
          (kind: LootKind.greenDiamond, weight: 8),
          (kind: LootKind.redDiamond, weight: 2),
        ],
        DestructibleTier.ruby: <({LootKind kind, int weight})>[
          (kind: LootKind.silverCoin, weight: 5),
          (kind: LootKind.goldCoin, weight: 25),
          (kind: LootKind.blueDiamond, weight: 35),
          (kind: LootKind.greenDiamond, weight: 23),
          (kind: LootKind.redDiamond, weight: 12),
        ],
      };

  static List<LootKind> rollDrops({required DestructibleTier tier, required int count, math.Random? random}) {
    final math.Random rng = random ?? _rng;
    final List<({LootKind kind, int weight})> weights = _tables[tier]!;
    int totalWeight = 0;
    for (final ({LootKind kind, int weight}) entry in weights) {
      totalWeight += entry.weight;
    }

    final List<LootKind> drops = <LootKind>[];
    for (int i = 0; i < count; i++) {
      int roll = rng.nextInt(totalWeight);
      for (final ({LootKind kind, int weight}) entry in weights) {
        roll -= entry.weight;
        if (roll < 0) {
          drops.add(entry.kind);
          break;
        }
      }
    }

    return drops;
  }

  static Treasure createTreasure(LootKind kind, {required Vector2 centerPosition}) {
    final Vector2 size = switch (kind) {
      LootKind.silverCoin || LootKind.goldCoin => Vector2.all(16),
      LootKind.blueDiamond || LootKind.greenDiamond || LootKind.redDiamond => Vector2.all(24),
    };
    final Vector2 topLeft = Vector2(centerPosition.x - size.x / 2, centerPosition.y - size.y / 2);

    return switch (kind) {
      LootKind.silverCoin => CoinTreasure(name: CoinType.silver.name, position: topLeft, size: size),
      LootKind.goldCoin => CoinTreasure(name: CoinType.gold.name, position: topLeft, size: size),
      LootKind.blueDiamond => DiamondTreasure(name: DiamondType.blue.name, position: topLeft, size: size),
      LootKind.greenDiamond => DiamondTreasure(name: DiamondType.green.name, position: topLeft, size: size),
      LootKind.redDiamond => DiamondTreasure(name: DiamondType.red.name, position: topLeft, size: size),
    };
  }
}
