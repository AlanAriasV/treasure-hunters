import 'package:flame/components.dart';

mixin HazardMixin on PositionComponent {
  double get contactDamage => 10.0;
  bool get isHazardActive => true;
  bool get appliesKnockback => true;
}
