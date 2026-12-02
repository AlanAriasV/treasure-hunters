import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

class SlideFadeTransition extends HookConsumerWidget {
  const SlideFadeTransition({
    required this.animation,
    required this.child,
    this.beginOffset = const Offset(0, -0.15),
    this.endOffset = Offset.zero,
    this.fadeCurve = Curves.easeOut,
    this.slideCurve = Curves.easeOutBack,
    this.playSfx = true,
    super.key,
  });

  final Animation<double> animation;
  final Offset beginOffset;
  final Offset endOffset;
  final Curve fadeCurve;
  final Curve slideCurve;
  final bool playSfx;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      if (!playSfx) return null;

      final GameAudio audio = ref.read(gameAudioProvider.notifier);

      void handleStatus(AnimationStatus status) {
        if (status == AnimationStatus.forward) {
          unawaited(audio.playSfx(Assets.audios.sfx.ui.overlayOpen));
        } else if (status == AnimationStatus.reverse) {
          unawaited(audio.playSfx(Assets.audios.sfx.ui.overlayClose));
        }
      }

      if (animation.status == AnimationStatus.forward) {
        unawaited(audio.playSfx(Assets.audios.sfx.ui.overlayOpen));
      }

      animation.addStatusListener(handleStatus);
      return () => animation.removeStatusListener(handleStatus);
    }, <Object?>[animation, playSfx]);

    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: fadeCurve)),
      child: SlideTransition(
        position: animation.drive(
          Tween<Offset>(begin: beginOffset, end: endOffset).chain(CurveTween(curve: slideCurve)),
        ),
        child: child,
      ),
    );
  }
}
