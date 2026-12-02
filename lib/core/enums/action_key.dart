import 'package:flutter/services.dart';

enum ActionKey {
  dropDown(LogicalKeyboardKey.keyS, 'S'),
  inventory(LogicalKeyboardKey.tab, 'TAB'),
  interaction(LogicalKeyboardKey.keyE, 'E'),
  jump(LogicalKeyboardKey.space, 'SPACE'),
  moveLeft(LogicalKeyboardKey.keyA, 'A'),
  moveRight(LogicalKeyboardKey.keyD, 'D'),
  pause(LogicalKeyboardKey.escape, 'ESC');

  const ActionKey(this.defaultKey, this.label);

  final LogicalKeyboardKey defaultKey;
  final String label;

  bool isPressed(Set<LogicalKeyboardKey> keysPressed) => keysPressed.contains(defaultKey);

  bool isJustPressed(KeyEvent event) => event is KeyDownEvent && event.logicalKey == defaultKey;
}
