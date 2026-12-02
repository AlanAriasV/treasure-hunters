import 'package:flutter/material.dart';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';

import 'package:treasure_hunters/game/game.dart';
import 'package:treasure_hunters/router/app_router.dart';

class GameOver extends HookWidget {
  const new(this.game, {super.key});

  final TreasureHuntersGame game;
  static const String overlayKey = 'GameOver';

  @override
  Widget build(BuildContext context) {
    final AnimationController controller = useAnimationController(duration: const Duration(milliseconds: 250));

    final Size size = MediaQuery.sizeOf(context);

    useEffect(() {
      controller.forward();

      return null;
    }, const <Object?>[]);

    return PixelUiScope(
      images: game.images,
      child: SlideFadeTransition(
        animation: controller,
        child: Center(
          child: SizedBox.fromSize(
            size: size * 0.3,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                PixelPanel.greenBoard(
                  padding: const EdgeInsets.all(48),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: <Widget>[
                      const Expanded(
                        child: PixelPanel.yellowPaper(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 16,
                            children: <Widget>[
                              PixelText('Do you want to', scale: 4.0),
                              PixelText('retry the level?', scale: 4.0),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 32,
                        children: <Widget>[
                          Expanded(
                            child: PixelButton.text(
                              ButtonColor.green,
                              icon: const PixelIcon(UiIcon.check),
                              text: const PixelText('yes', scale: 3.0),
                              onTap: () => IrisTransition.run(game.restartLevel),
                            ),
                          ),
                          Expanded(
                            child: PixelButton.text(
                              ButtonColor.yellow,
                              icon: const PixelIcon(UiIcon.close),
                              text: const PixelText('no', scale: 3.0),
                              onTap: () {
                                final void Function(String location, {Object? extra}) go = context.go;

                                IrisTransition.run(() async {
                                  await game.prepareExitToMenu();
                                  go(AppRoutes.home);
                                });
                              },
                            ),
                          ),
                        ],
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
                      child: PixelText('game over', scale: 3.5, font: PixelTextFont.big),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
