import 'package:flutter/widgets.dart' hide Image;

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:treasure_hunters/game/game.dart';
import 'package:treasure_hunters/router/app_router.dart';

class PauseMenu extends HookConsumerWidget {
  const new(this.game, {super.key});

  final TreasureHuntersGame game;
  static const String overlayKey = 'PauseMenu';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AnimationController controller = useAnimationController(duration: const Duration(milliseconds: 250));
    final Size size = MediaQuery.sizeOf(context);
    final String levelLabel = game.world is LevelWorld
        ? GameLevels.byId((game.world as LevelWorld).id).codeLabel
        : 'world 1-1';

    Future<void> closeMenu() async {
      await controller.reverse();

      if (context.mounted) {
        game.overlays.remove(overlayKey);
        game.resumeEngine();
      }
    }

    ref.listen<bool>(overlayVisibleProvider(overlayKey), (bool? prev, bool next) {
      if (!next) closeMenu();
    });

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
            size: Size(size.width * 0.3, size.height * 0.6),
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                PixelPanel.greenBoard(
                  padding: const EdgeInsets.all(60),
                  child: Column(
                    spacing: 16,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        flex: 2,
                        child: SettingsPanel(
                          footer: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 16,
                            children: <Widget>[
                              const PixelIcon(UiIcon.tree, scale: 4.0),
                              PixelText(levelLabel, scale: 4.0),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        spacing: 16,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          PixelButton.text(
                            ButtonColor.green,
                            onTap: closeMenu,
                            text: const PixelText('resume', scale: 3.5),
                            icon: const PixelIcon(UiIcon.play, scale: 3.5),
                          ),
                          PixelButton.icon(
                            ButtonColor.yellow,
                            onTap: () => IrisTransition.run(game.restartLevel),
                            icon: const PixelIcon(UiIcon.skipForward, scale: 3.5),
                          ),
                          PixelButton.icon(
                            ButtonColor.yellow,
                            onTap: () {
                              final void Function(String location, {Object? extra}) go = context.go;

                              IrisTransition.run(() async {
                                await game.prepareExitToMenu();
                                go(AppRoutes.home);
                              });
                            },
                            icon: const PixelIcon(UiIcon.home, scale: 3.5),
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
                      child: PixelText('menu', scale: 3.5, font: PixelTextFont.big),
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
