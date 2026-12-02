import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import 'package:flame/flame.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:talker_riverpod_logger/talker_riverpod_logger.dart';
import 'package:window_manager/window_manager.dart';

import 'package:treasure_hunters/app.dart';
import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';
import 'package:treasure_hunters/hive_registrar.g.dart';

void main() {
  final Talker talker = TalkerFlutter.init(settings: TalkerSettings());

  runZonedGuarded<void>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    if (Platform.isAndroid || Platform.isIOS) {
      Flame.device.fullScreen();
      Flame.device.setLandscape();
    } else if (Platform.isWindows) {
      _configureWindowsWindow();
    }

    await Hive.initFlutter();
    Hive.registerAdapters();
    await Hive.openBox<GameProfileState>(GameProfile.boxName);
    await Hive.openBox<SettingsState>(Settings.boxName);

    final ProviderContainer container = ProviderContainer(
      observers: <ProviderObserver>[TalkerRiverpodObserver(talker: talker)],
      overrides: <Override>[talkerProvider.overrideWithValue(talker)],
    );

    runApp(UncontrolledProviderScope(container: container, child: const App()));
  }, (Object error, StackTrace stack) => talker.handle(error, stack, 'Unhandled Exception'));
}

void _configureWindowsWindow() {
  bool configured = false;
  ListenerId? listenerId;

  void apply(Window window) {
    if (configured) return;
    configured = true;

    if (listenerId != null) {
      WindowManager.instance.removeListener(listenerId!);
      listenerId = null;
    }

    window.isFullScreen = true;
    window.aspectRatio = 16 / 9;
  }

  final Window? current = WindowManager.instance.getCurrent();
  if (current != null) {
    apply(current);
    return;
  }

  listenerId = WindowManager.instance.addListener((WindowEvent event) {
    if (configured) return;
    if (event is! WindowCreatedEvent && event is! WindowFocusedEvent) return;

    final Window? window = WindowManager.instance.get(event.windowId);
    if (window != null) apply(window);
  });

  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (configured) return;

    final Window? window = WindowManager.instance.getCurrent();
    if (window != null) apply(window);
  });
}
