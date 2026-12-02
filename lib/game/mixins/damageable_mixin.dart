import 'package:flame/components.dart';

import 'package:treasure_hunters/core/core.dart';

mixin DamageableMixin on PositionComponent {
  late double health = maxHealth;

  double get maxHealth;
  bool get isDead => health <= 0;

  void takeDamage(double amount) {
    requireNonNegative(amount, 'amount');
    if (isDead) return;

    health = (health - amount).clamp(0.0, maxHealth);
    if (isDead) {
      onDeath();
    } else {
      onDamaged(amount);
    }
  }

  void onDamaged(double amount) {}
  void onDeath() {}
}
