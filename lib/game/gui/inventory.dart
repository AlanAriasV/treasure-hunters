import 'dart:math';

import 'package:flutter/material.dart';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:treasure_hunters/game/game.dart';

class Inventory extends HookConsumerWidget {
  const new(this.game, {super.key});

  final TreasureHuntersGame game;
  static const String overlayKey = 'Inventory';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AnimationController controller = useAnimationController(duration: const Duration(milliseconds: 250));

    final Size size = MediaQuery.sizeOf(context);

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
            size: Size(size.width * 0.51, size.height * 0.5),
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                PixelPanel.yellowBoard(
                  padding: const EdgeInsets.only(right: 32, bottom: 32, left: 32, top: 48),
                  child: Row(
                    spacing: 44,
                    children: <Widget>[
                      const Expanded(child: _Bounty()),
                      Expanded(child: _Potions(game)),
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
                      child: PixelText('inventory', scale: 3.5, font: PixelTextFont.big),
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

class _Bounty extends ConsumerWidget {
  const _Bounty();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Set<int> collectedSkulls = ref.read(collectedSkullsProvider);
    final int coins = ref.read(coinsCountProvider);
    final int diamonds = ref.read(diamondsCountProvider);
    final bool hasSword = ref.read(hasSwordProvider);
    final bool hasChestKey = ref.read(hasChestKeyProvider);

    Widget buildSkull(int index, {bool elevated = false}) {
      final bool isCollected = collectedSkulls.contains(index);

      return Padding(
        padding: EdgeInsets.only(top: elevated ? 0 : 64, bottom: elevated ? 64 : 0),
        child: PixelSpriteAnimation.sprite(
          UiAnimatedSprite.goldenSkull,
          scale: 6.0,
          playing: isCollected,
          color: isCollected ? null : const Color(0xAE000000),
        ),
      );
    }

    return Column(
      spacing: 16,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 20,
                children: <Widget>[buildSkull(0), buildSkull(1, elevated: true), buildSkull(2)],
              ),
            ),
          ),
        ),
        PixelPanel.yellowPaper(
          height: 125,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              Transform.rotate(
                angle: -pi / 2,
                child: PixelSpriteAnimation.sprite(
                  UiAnimatedSprite.swordIdle,
                  playing: false,
                  color: hasSword ? null : const Color(0xAE000000),
                ),
              ),
              PixelSpriteAnimation.sprite(
                UiAnimatedSprite.chestKey,
                playing: false,
                color: hasChestKey ? null : const Color(0xAE000000),
              ),
              Row(
                spacing: 4,
                children: <Widget>[
                  const SizedBox(
                    width: 62,
                    height: 52,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        Positioned(
                          left: 0,
                          top: 0,
                          child: PixelSpriteAnimation.sprite(UiAnimatedSprite.silverCoin, playing: false),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: PixelSpriteAnimation.sprite(UiAnimatedSprite.goldCoin, playing: false),
                        ),
                      ],
                    ),
                  ),
                  PixelText('x$coins', scale: 3.0),
                ],
              ),
              const Spacer(),
              Row(
                spacing: 6,
                children: <Widget>[
                  const SizedBox(
                    width: 64,
                    height: 56,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        Positioned(
                          bottom: -10,
                          left: -12,
                          child: PixelSpriteAnimation.sprite(UiAnimatedSprite.blueDiamond, scale: 2.5, playing: false),
                        ),
                        Positioned(
                          bottom: -10,
                          right: -12,
                          child: PixelSpriteAnimation.sprite(UiAnimatedSprite.greenDiamond, scale: 2.5, playing: false),
                        ),
                        Positioned(
                          top: -10,
                          left: 2,
                          child: PixelSpriteAnimation.sprite(UiAnimatedSprite.redDiamond, scale: 2.5, playing: false),
                        ),
                      ],
                    ),
                  ),
                  PixelText('x$diamonds', scale: 3.0),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Potions extends HookConsumerWidget {
  const _Potions(this.game);

  final TreasureHuntersGame game;

  static const double _panelScale = 3.0;
  static const double _slotSize = 24.0 * _panelScale;
  static const double _frameH = 7.0 * _panelScale;
  static const double _frameV = 9.0 * _panelScale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ValueNotifier<PotionType?> selectedPotion = useState(null);

    final int healingPotionsCount = ref.watch(potionCountProvider(PotionType.healing));
    final int majorHealingPotionsCount = ref.watch(potionCountProvider(PotionType.majorHealing));
    final int speedPotionsCount = ref.watch(potionCountProvider(PotionType.speed));

    return Column(
      spacing: 16,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: PixelPanel.inventory(
            scale: _panelScale,
            width: _frameH * 2 + _slotSize * 3,
            grid: UiPanelGrids.inventory3x1,
            padding: const EdgeInsets.symmetric(horizontal: _frameH, vertical: _frameV),
            child: Row(
              children: <Widget>[
                _PotionSlot(
                  isSelected: selectedPotion.value?.isHealing ?? false,
                  size: _slotSize,
                  count: healingPotionsCount,
                  sprite: UiAnimatedSprite.redPotion,
                  onTap: () => selectedPotion.value = selectedPotion.value == null || !selectedPotion.value!.isHealing
                      ? PotionType.healing
                      : null,
                ),
                _PotionSlot(
                  isSelected: selectedPotion.value?.isMajorHealing ?? false,
                  size: _slotSize,
                  count: majorHealingPotionsCount,
                  sprite: UiAnimatedSprite.greenPotion,
                  onTap: () =>
                      selectedPotion.value = selectedPotion.value == null || !selectedPotion.value!.isMajorHealing
                      ? PotionType.majorHealing
                      : null,
                ),
                _PotionSlot(
                  isSelected: selectedPotion.value?.isSpeed ?? false,
                  size: _slotSize,
                  count: speedPotionsCount,
                  sprite: UiAnimatedSprite.bluePotion,
                  onTap: () => selectedPotion.value = selectedPotion.value == null || !selectedPotion.value!.isSpeed
                      ? PotionType.speed
                      : null,
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: PixelPanel.yellowPaper(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 16,
              children: selectedPotion.value == null
                  ? <Widget>[
                      const PixelText('select a potion', scale: 4.0),
                      const PixelText('to see details', scale: 4.0),
                    ]
                  : <Widget>[
                      ...switch (selectedPotion.value!) {
                        PotionType.healing => <Widget>[
                          const PixelText('healing potion', scale: 4.0),
                          PixelText('heals +${selectedPotion.value!.value} hp', scale: 4.0),
                        ],
                        PotionType.majorHealing => <Widget>[
                          const PixelText('major healing potion', scale: 4.0),
                          PixelText('heals +${selectedPotion.value!.value} hp', scale: 4.0),
                        ],
                        PotionType.speed => <Widget>[
                          const PixelText('speed potion', scale: 4.0),
                          PixelText('multiply speed by x${selectedPotion.value!.value}', scale: 4.0),
                        ],
                      },
                      const Divider(color: Color(0xFF000000)),
                      const PixelText('use this potion?', scale: 4.0),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 32,
                        children: <Widget>[
                          Expanded(
                            child: PixelButton.text(
                              ButtonColor.green,
                              icon: const PixelIcon(UiIcon.check),
                              text: const PixelText('yes', scale: 3.0),
                              onTap: () {
                                if (game.world case final LevelWorld world) {
                                  world.player.usePotion(selectedPotion.value!);
                                }
                                selectedPotion.value = null;
                              },
                            ),
                          ),
                          Expanded(
                            child: PixelButton.text(
                              ButtonColor.yellow,
                              icon: const PixelIcon(UiIcon.close),
                              text: const PixelText('no', scale: 3.0),
                              onTap: () => selectedPotion.value = null,
                            ),
                          ),
                        ],
                      ),
                    ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PotionSlot extends HookWidget {
  const _PotionSlot({
    required this.isSelected,
    required this.size,
    required this.count,
    required this.onTap,
    required this.sprite,
  });

  final bool isSelected;
  final double size;
  final int count;
  final VoidCallback onTap;
  final UiAnimatedSprite sprite;

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> isHovered = useState(false);
    final ValueNotifier<bool> isPressed = useState(false);

    final bool isEnabled = count > 0;
    final double spriteScale = !isEnabled
        ? 1.0
        : isPressed.value
        ? 0.92
        : isHovered.value
        ? 1.2
        : 1.0;
    final double liftY = (isEnabled && isHovered.value && !isPressed.value) || isSelected ? -3.0 : 0.0;

    return MouseRegion(
      cursor: isEnabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => isHovered.value = true,
      onExit: (_) {
        isHovered.value = false;
        isPressed.value = false;
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isEnabled ? onTap : null,
        onTapDown: isEnabled ? (_) => isPressed.value = true : null,
        onTapUp: isEnabled ? (_) => isPressed.value = false : null,
        onTapCancel: isEnabled ? () => isPressed.value = false : null,
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: isPressed.value ? 60 : 140),
                  curve: isPressed.value ? Curves.easeOut : Curves.easeOutBack,
                  transform: Matrix4.translationValues(0, liftY, 0),
                  child: AnimatedScale(
                    duration: Duration(milliseconds: isPressed.value ? 60 : 140),
                    curve: isPressed.value ? Curves.easeOut : Curves.easeOutBack,
                    scale: isSelected ? 1.2 : spriteScale,
                    child: Opacity(
                      opacity: isEnabled ? 1.0 : 0.45,
                      child: PixelSpriteAnimation.sprite(
                        sprite,
                        scale: 2.8,
                        playing: isHovered.value || isSelected,
                        color: isEnabled ? null : const Color(0x55000000),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -10,
                child: Opacity(
                  opacity: isEnabled ? 1.0 : 0.72,
                  child: PixelPanel.smallTopBanner(
                    scale: 1.15,
                    padding: const EdgeInsets.only(top: 2.0),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: PixelText('$count', scale: 1.7, color: isEnabled ? null : const Color(0x9933221A)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
