import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';
import 'package:treasure_hunters/router/app_router.dart';

class LevelComplete extends HookConsumerWidget {
  const new(this.game, {super.key});

  final TreasureHuntersGame game;
  static const String overlayKey = 'LevelComplete';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AnimationController controller = useAnimationController(duration: const Duration(milliseconds: 280));
    final LevelSessionState session = ref.watch(levelSessionProvider);
    final GameLevel level = GameLevels.byId(session.levelId);
    final Size size = MediaQuery.sizeOf(context);
    final Size modalSize = Size(
      (size.width * 0.44).clamp(480.0, 660.0),
      (size.height * 0.62).clamp(440.0, 560.0),
    );

    final List<int> orderedCollectedSkulls = <int>[0, 1, 2]
        .where((int index) => session.collectedSkulls.contains(index))
        .toList();

    useEffect(() {
      controller.forward();
      return null;
    }, const <Object?>[]);

    void goHome() {
      final GoRouter router = GoRouter.of(context);
      IrisTransition.run(() async {
        await game.prepareExitToMenu();
        router.go(AppRoutes.home);
      });
    }

    return PixelUiScope(
      images: game.images,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          FadeTransition(
            opacity: CurvedAnimation(parent: controller, curve: Curves.easeOut),
            child: const ColoredBox(color: Color(0x55000000)),
          ),
          SlideFadeTransition(
            animation: controller,
            child: Center(
              child: SizedBox.fromSize(
                size: modalSize,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    PixelPanel.greenBoard(
                      padding: const EdgeInsets.fromLTRB(48, 56, 48, 36),
                      child: Column(
                        spacing: 18,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 12,
                            children: <Widget>[
                              PixelIcon(level.icon, scale: 3.2),
                              PixelText('${level.codeLabel} - ${level.title}', scale: 3.0),
                            ],
                          ),
                          Expanded(
                            child: PixelPanel.yellowPaper(
                              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                              child: Column(
                                spacing: 16,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Expanded(
                                    child: Center(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          spacing: 24,
                                          children: <Widget>[
                                            _VictorySkull(
                                              alreadyUnlocked: session.alreadyUnlockedSkulls.contains(0),
                                              isCollected: session.collectedSkulls.contains(0),
                                              revealOrder: orderedCollectedSkulls.indexOf(0),
                                            ),
                                            _VictorySkull(
                                              alreadyUnlocked: session.alreadyUnlockedSkulls.contains(1),
                                              isCollected: session.collectedSkulls.contains(1),
                                              revealOrder: orderedCollectedSkulls.indexOf(1),
                                              elevated: true,
                                            ),
                                            _VictorySkull(
                                              alreadyUnlocked: session.alreadyUnlockedSkulls.contains(2),
                                              isCollected: session.collectedSkulls.contains(2),
                                              revealOrder: orderedCollectedSkulls.indexOf(2),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  _BootySummaryRow(coins: session.coins, diamonds: session.diamonds),
                                ],
                              ),
                            ),
                          ),
                          Center(
                            child: SizedBox(
                              width: 240,
                              child: PixelButton.text(
                                ButtonColor.green,
                                onTap: goHome,
                                icon: const PixelIcon(UiIcon.home, scale: 3.5),
                                text: const PixelText('home', scale: 3.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Positioned(
                      top: -26,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: PixelPanel.smallTopBanner(
                          padding: EdgeInsets.symmetric(horizontal: 75, vertical: 5.0),
                          scale: 4.0,
                          child: PixelText('level clear', scale: 3.5, font: PixelTextFont.big),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -32,
                      right: -22,
                      child: ScaleTransition(
                        scale: CurvedAnimation(parent: controller, curve: Curves.easeOutBack),
                        child: Transform.rotate(
                          angle: 0.14,
                          child: const PixelSpriteAnimation.sprite(UiAnimatedSprite.mapFragment, scale: 4.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VictorySkull extends HookConsumerWidget {
  const _VictorySkull({
    required this.alreadyUnlocked,
    required this.isCollected,
    required this.revealOrder,
    this.elevated = false,
  });

  final bool alreadyUnlocked;
  final bool isCollected;
  final int revealOrder;
  final bool elevated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AnimationController revealController = useAnimationController(duration: const Duration(milliseconds: 420));
    final ValueNotifier<bool> hasRevealed = useState(false);

    useEffect(() {
      if (!isCollected || revealOrder < 0) return null;

      final Timer timer = Timer(Duration(milliseconds: 380 + revealOrder * 380), () {
        if (!context.mounted) return;
        hasRevealed.value = true;
        revealController.forward();
        unawaited(ref.read(gameAudioProvider.notifier).playSfx(Assets.audios.sfx.treasures.pickup.goldSkull));
      });

      return timer.cancel;
    }, <Object?>[isCollected, revealOrder]);

    final Animation<double> fade = CurvedAnimation(parent: revealController, curve: Curves.easeOut);
    final double startScale = alreadyUnlocked ? 1.0 : 0.9;
    final Animation<double> scale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: startScale, end: 1.2).chain(CurveTween(curve: Curves.easeOut)),
        weight: 55,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.2, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 45,
      ),
    ]).animate(revealController);

    return Padding(
      padding: EdgeInsets.only(top: elevated ? 0 : 28, bottom: elevated ? 28 : 0),
      child: AnimatedBuilder(
        animation: revealController,
        builder: (BuildContext context, Widget? child) {
          final double currentScale = hasRevealed.value ? scale.value : 1.0;

          if (alreadyUnlocked) {
            return Transform.scale(
              scale: currentScale,
              child: const PixelSpriteAnimation.sprite(UiAnimatedSprite.goldenSkull, scale: 4.2),
            );
          }

          final double progress = fade.value;

          return Transform.scale(
            scale: currentScale,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Opacity(
                  opacity: (0.35 * (1.0 - progress)).clamp(0.0, 1.0),
                  child: const PixelSpriteAnimation.sprite(
                    UiAnimatedSprite.goldenSkull,
                    scale: 4.2,
                    playing: false,
                    color: Color(0xAE000000),
                  ),
                ),
                if (isCollected && hasRevealed.value)
                  Opacity(
                    opacity: progress.clamp(0.0, 1.0),
                    child: const PixelSpriteAnimation.sprite(UiAnimatedSprite.goldenSkull, scale: 4.2),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BootySummaryRow extends StatelessWidget {
  const _BootySummaryRow({required this.coins, required this.diamonds});

  final int coins;
  final int diamonds;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: <Widget>[
      Row(
        spacing: 8,
        children: <Widget>[
          const SizedBox(
            width: 62,
            height: 52,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(left: 0, top: 0, child: PixelSpriteAnimation.sprite(UiAnimatedSprite.silverCoin)),
                Positioned(right: 0, bottom: 0, child: PixelSpriteAnimation.sprite(UiAnimatedSprite.goldCoin)),
              ],
            ),
          ),
          _AnimatedCountText(target: coins, delay: const Duration(milliseconds: 320)),
        ],
      ),
      Row(
        spacing: 10,
        children: <Widget>[
          const SizedBox(
            width: 64,
            height: 56,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  bottom: -8,
                  left: -10,
                  child: PixelSpriteAnimation.sprite(UiAnimatedSprite.blueDiamond, scale: 2.4),
                ),
                Positioned(
                  bottom: -8,
                  right: -10,
                  child: PixelSpriteAnimation.sprite(UiAnimatedSprite.greenDiamond, scale: 2.4),
                ),
                Positioned(
                  top: -8,
                  left: 2,
                  child: PixelSpriteAnimation.sprite(UiAnimatedSprite.redDiamond, scale: 2.4),
                ),
              ],
            ),
          ),
          _AnimatedCountText(target: diamonds, delay: const Duration(milliseconds: 440)),
        ],
      ),
    ],
  );
}

class _AnimatedCountText extends HookWidget {
  const _AnimatedCountText({required this.target, required this.delay});

  final int target;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final Duration duration = Duration(milliseconds: (450 + target * 12).clamp(450, 1100));
    final AnimationController controller = useAnimationController(duration: duration, keys: <Object?>[duration]);

    useEffect(() {
      if (target <= 0) return null;

      final Timer timer = Timer(delay, () {
        if (context.mounted) controller.forward(from: 0.0);
      });

      return timer.cancel;
    }, <Object?>[target, delay]);

    final Animation<double> curved = CurvedAnimation(parent: controller, curve: Curves.easeOutCubic);

    return AnimatedBuilder(
      animation: curved,
      builder: (BuildContext context, Widget? child) {
        final int displayValue = target <= 0 ? 0 : (target * curved.value).round();
        return PixelText('x$displayValue', scale: 3.5);
      },
    );
  }
}
