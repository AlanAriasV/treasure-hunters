import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

class Pressable extends HookConsumerWidget {
  const Pressable({
    required this.onTap,
    required this.child,
    this.onHold,
    this.holdDelay = const Duration(milliseconds: 350),
    this.holdInterval = const Duration(milliseconds: 80),
    this.pressedScale = 0.9,
    this.playSfx = true,
    this.sfxPath,
    super.key,
  });

  final VoidCallback? onTap;
  final VoidCallback? onHold;
  final Duration holdDelay;
  final Duration holdInterval;
  final double pressedScale;
  final bool playSfx;
  final String? sfxPath;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ValueNotifier<double> pressScale = useState(1.0);
    final ObjectRef<Timer?> activeTimer = useRef<Timer?>(null);
    final ObjectRef<bool> didRepeat = useRef<bool>(false);
    final ObjectRef<VoidCallback?> latestOnHold = useRef<VoidCallback?>(onHold)..value = onHold;

    final bool isEnabled = onTap != null || onHold != null;
    final bool isPressed = isEnabled && pressScale.value < 1.0;

    void cancelTimer() {
      activeTimer.value?.cancel();
      activeTimer.value = null;
    }

    void handleTap() {
      if (playSfx) {
        unawaited(ref.read(gameAudioProvider.notifier).playSfx(sfxPath ?? Assets.audios.sfx.ui.buttonClick));
      }
      onTap?.call();
    }

    void handleTapDown(TapDownDetails _) {
      pressScale.value = pressedScale;
      didRepeat.value = false;
      cancelTimer();

      if (latestOnHold.value == null) return;

      activeTimer.value = Timer(holdDelay, () {
        didRepeat.value = true;
        latestOnHold.value?.call();
        activeTimer.value = Timer.periodic(holdInterval, (_) => latestOnHold.value?.call());
      });
    }

    void handleTapEnd() {
      cancelTimer();
      pressScale.value = 1.0;
    }

    useEffect(
      () =>
          () => activeTimer.value?.cancel(),
      const <Object?>[],
    );

    return MouseRegion(
      cursor: isEnabled ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        onTap: isEnabled && !didRepeat.value && onTap != null ? handleTap : null,
        onTapCancel: isEnabled ? handleTapEnd : null,
        onTapUp: isEnabled ? (_) => handleTapEnd() : null,
        onTapDown: isEnabled ? handleTapDown : null,
        child: AnimatedScale(
          duration: Duration(milliseconds: isPressed ? 50 : 120),
          curve: isPressed ? Curves.easeOut : Curves.easeOutBack,
          scale: isEnabled ? pressScale.value : 1.0,
          child: child,
        ),
      ),
    );
  }
}
