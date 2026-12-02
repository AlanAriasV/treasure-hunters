import 'package:flame/components.dart';
import 'package:talker_flutter/talker_flutter.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

mixin TalkerMixin on Component, HasGameReference<TreasureHuntersGame> {
  Talker? _talker;

  String get _name => runtimeType.toString();

  Talker get talker => (_talker ??= game.ref.read(talkerProvider))!;

  @override
  void onMount() {
    super.onMount();
    _talker ??= talker;
  }

  void log(
    String message, {
    String? name,
    LogLevel logLevel = LogLevel.debug,
    AnsiPen? pen,
    Object? exception,
    StackTrace? stackTrace,
  }) {
    assert(message.isNotEmpty, 'message must not be empty');
    assert(name == null || name.isNotEmpty, 'name must be null or not empty');

    talker.logCustom(
      TalkerLog(
        '\n$message',
        title: '$_name${name != null ? ' - $name' : ''}',
        logLevel: logLevel,
        pen: pen,
        exception: exception,
        stackTrace: stackTrace,
      ),
    );
  }
}
