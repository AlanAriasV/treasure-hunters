import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart' hide Text;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';
import 'package:treasure_hunters/router/router.dart';

class HomeScreen extends HookConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final _HomeBackgroundGame backgroundGame = useMemoized(_HomeBackgroundGame.new);

    useEffect(() {
      unawaited(ref.read(gameAudioProvider.notifier).playBgm(Assets.audios.music.home));
      return null;
    }, const <Object?>[]);

    void startLevel(BuildContext context, GameLevel level) {
      final GameAudio audio = ref.read(gameAudioProvider.notifier);

      final void Function(String location, {Object? extra}) go = context.go;
      IrisTransition.run(() async {
        await audio.stopBgm();
        go(AppRoutes.gameForLevel(level.id));
      }, holdDuration: const Duration(milliseconds: 220));
    }

    return Scaffold(
      body: GameWidget<_HomeBackgroundGame>(
        game: backgroundGame,
        overlayBuilderMap: <String, OverlayWidgetBuilder<_HomeBackgroundGame>>{
          _HomeBackgroundGame.menuOverlayKey: (BuildContext context, _HomeBackgroundGame game) => PixelUiScope(
            images: game.images,
            child: SafeArea(
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  Positioned(
                    top: 24,
                    left: 24,
                    child: PixelButton.icon(
                      ButtonColor.yellow,
                      scale: 4.5,
                      padding: const EdgeInsets.only(bottom: 2),
                      icon: const PixelIcon(UiIcon.gamepad, scale: 3.5),
                      onTap: () => game.overlays.add(_HomeBackgroundGame.controlsOverlayKey),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        const PixelText('treasure', font: PixelTextFont.big, scale: 7.0),
                        const SizedBox(height: 24),
                        const PixelText('hunters', font: PixelTextFont.big, scale: 7.0),
                        const SizedBox(height: 48),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 24,
                          children: <Widget>[
                            PixelButton.icon(
                              ButtonColor.yellow,
                              scale: 6.0,
                              padding: const EdgeInsets.only(bottom: 3),
                              icon: const PixelIcon(UiIcon.grid, scale: 5.0),
                              onTap: () => game.overlays.add(_HomeBackgroundGame.levelsOverlayKey),
                            ),
                            PixelButton.icon(
                              ButtonColor.yellow,
                              scale: 12.5,
                              padding: const EdgeInsets.only(bottom: 16),
                              icon: const PixelIcon(UiIcon.play, scale: 10.0),
                              onTap: () => startLevel(context, GameLevels.defaultLevel),
                            ),
                            PixelButton.icon(
                              ButtonColor.yellow,
                              scale: 6.0,
                              padding: const EdgeInsets.only(bottom: 3),
                              icon: const PixelIcon(UiIcon.circle, scale: 5.0),
                              onTap: () => game.overlays.add(_HomeBackgroundGame.settingsOverlayKey),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _HomeBackgroundGame.controlsOverlayKey: (BuildContext context, _HomeBackgroundGame game) =>
              _HomeControlsOverlay(game: game),
          _HomeBackgroundGame.settingsOverlayKey: (BuildContext context, _HomeBackgroundGame game) =>
              _HomeSettingsOverlay(game: game),
          _HomeBackgroundGame.levelsOverlayKey: (BuildContext context, _HomeBackgroundGame game) =>
              _HomeLevelSelectOverlay(game: game, onSelectLevel: (GameLevel level) => startLevel(context, level)),
        },
      ),
    );
  }
}

class _HomeModalOverlay extends HookWidget {
  const _HomeModalOverlay({
    required this.game,
    required this.overlayKey,
    required this.bannerTitle,
    required this.modalSize,
    required this.builder,
    this.boardPadding = const EdgeInsets.fromLTRB(48, 56, 48, 36),
  });

  final _HomeBackgroundGame game;
  final String overlayKey;
  final String bannerTitle;
  final Size modalSize;
  final EdgeInsetsGeometry boardPadding;
  final Widget Function(BuildContext context, Future<void> Function() closeModal) builder;

  @override
  Widget build(BuildContext context) {
    final AnimationController controller = useAnimationController(duration: const Duration(milliseconds: 250));
    final ObjectRef<bool> isClosing = useRef<bool>(false);

    Future<void> closeModal() async {
      if (isClosing.value) return;
      isClosing.value = true;

      await controller.reverse();
      if (context.mounted) game.overlays.remove(overlayKey);
    }

    useEffect(() {
      controller.forward();
      return null;
    }, const <Object?>[]);

    return PixelUiScope(
      images: game.images,
      child: Focus(
        autofocus: true,
        onKeyEvent: (FocusNode node, KeyEvent event) {
          if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.escape) {
            closeModal();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: closeModal,
              child: FadeTransition(
                opacity: CurvedAnimation(parent: controller, curve: Curves.easeOut),
                child: const ColoredBox(color: Color(0x88000000)),
              ),
            ),
            SlideFadeTransition(
              animation: controller,
              child: Center(
                child: SizedBox.fromSize(
                  size: modalSize,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      PixelPanel.greenBoard(padding: boardPadding, child: builder(context, closeModal)),
                      Positioned(
                        top: -26,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: PixelPanel.smallTopBanner(
                            padding: const EdgeInsets.symmetric(horizontal: 75, vertical: 5.0),
                            scale: 4.0,
                            child: PixelText(bannerTitle, scale: 3.5, font: PixelTextFont.big),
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
      ),
    );
  }
}

class _HomeSettingsOverlay extends StatelessWidget {
  const _HomeSettingsOverlay({required this.game});

  final _HomeBackgroundGame game;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final Size modalSize = Size((size.width * 0.34).clamp(440.0, 620.0), (size.height * 0.56).clamp(420.0, 560.0));

    return _HomeModalOverlay(
      game: game,
      overlayKey: _HomeBackgroundGame.settingsOverlayKey,
      bannerTitle: 'options',
      modalSize: modalSize,
      builder: (BuildContext context, Future<void> Function() closeModal) => Column(
        spacing: 20,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Expanded(child: SettingsPanel(title: null)),
          Center(
            child: SizedBox(
              width: 220,
              child: PixelButton.text(
                ButtonColor.yellow,
                onTap: closeModal,
                icon: const PixelIcon(UiIcon.close, scale: 3.5),
                text: const PixelText('close', scale: 3.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeLevelSelectOverlay extends ConsumerWidget {
  const _HomeLevelSelectOverlay({required this.game, required this.onSelectLevel});

  final _HomeBackgroundGame game;
  final void Function(GameLevel level) onSelectLevel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GameProfileState profile = ref.watch(gameProfileProvider);
    final Size size = MediaQuery.sizeOf(context);
    final Size modalSize = Size((size.width * 0.56).clamp(620.0, 860.0), (size.height * 0.62).clamp(460.0, 580.0));

    return _HomeModalOverlay(
      game: game,
      overlayKey: _HomeBackgroundGame.levelsOverlayKey,
      bannerTitle: 'levels',
      modalSize: modalSize,
      boardPadding: const EdgeInsets.fromLTRB(44, 56, 44, 36),
      builder: (BuildContext context, Future<void> Function() closeModal) => Column(
        spacing: 20,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: Row(
              spacing: 24,
              children: GameLevels.all
                  .map(
                    (GameLevel level) => Expanded(
                      child: _LevelCard(
                        level: level,
                        record: profile.levelsProgress[level.id] ?? const LevelRecord(),
                        onPlay: () => onSelectLevel(level),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Center(
            child: SizedBox(
              width: 220,
              child: PixelButton.text(
                ButtonColor.yellow,
                onTap: closeModal,
                icon: const PixelIcon(UiIcon.close, scale: 3.5),
                text: const PixelText('close', scale: 3.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.level, required this.record, required this.onPlay});

  final GameLevel level;
  final LevelRecord record;
  final VoidCallback onPlay;

  Widget _buildSkull(int index, {bool elevated = false}) {
    final bool isUnlocked = record.unlockedSkulls.contains(index);

    return Padding(
      padding: EdgeInsets.only(top: elevated ? 0 : 14, bottom: elevated ? 14 : 0),
      child: PixelSpriteAnimation.sprite(
        UiAnimatedSprite.goldenSkull,
        scale: 2.3,
        playing: isUnlocked,
        color: isUnlocked ? null : const Color(0xAE000000),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PixelPanel.yellowPaper(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
    child: Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10,
          children: <Widget>[
            PixelIcon(level.icon, scale: 3.5),
            PixelText('level ${level.number}', font: PixelTextFont.big, scale: 2.4),
          ],
        ),
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: PixelText(level.title, scale: 3.0),
          ),
        ),
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: <Widget>[
                  PixelSpriteAnimation.sprite(level.emblem, scale: 3.5),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 10,
                    children: <Widget>[_buildSkull(0), _buildSkull(1, elevated: true), _buildSkull(2)],
                  ),
                ],
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: <Widget>[
            PixelIcon(record.completed ? UiIcon.trophy : UiIcon.skull, scale: 2.8),
            PixelText(record.completed ? 'cleared' : '${record.unlockedSkulls.length}/3 skulls', scale: 2.6),
          ],
        ),
        PixelButton.text(
          ButtonColor.green,
          onTap: onPlay,
          icon: const PixelIcon(UiIcon.play, scale: 3.0),
          text: const PixelText('play', scale: 3.0),
        ),
      ],
    ),
  );
}

class _HomeControlsOverlay extends StatelessWidget {
  const _HomeControlsOverlay({required this.game});

  final _HomeBackgroundGame game;

  @override
  Widget build(BuildContext context) {
    final $AssetsImagesControllersKeyboardGen keyboard = Assets.images.controllers.keyboard;
    final Size size = MediaQuery.sizeOf(context);
    final Size modalSize = Size((size.width * 0.58).clamp(620.0, 860.0), (size.height * 0.64).clamp(450.0, 580.0));

    return _HomeModalOverlay(
      game: game,
      overlayKey: _HomeBackgroundGame.controlsOverlayKey,
      bannerTitle: 'controls',
      modalSize: modalSize,
      boardPadding: const EdgeInsets.fromLTRB(44, 56, 44, 36),
      builder: (BuildContext context, Future<void> Function() closeModal) => Column(
        spacing: 20,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: PixelPanel.yellowPaper(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Row(
                spacing: 28,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        _ControlRow(
                          label: 'move',
                          keys: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: <Widget>[
                              PixelKeyCap.action(ActionKey.moveLeft),
                              PixelKeyCap.action(ActionKey.moveRight),
                            ],
                          ),
                        ),
                        _ControlRow(label: 'jump x2', keys: PixelKeyCap.action(ActionKey.jump)),
                        _ControlRow(label: 'drop down', keys: PixelKeyCap.action(ActionKey.dropDown)),
                        _ControlRow(label: 'interact', keys: PixelKeyCap.action(ActionKey.interaction)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        _ControlRow(
                          label: 'attack',
                          keys: _MouseKeySprite(assetPath: keyboard.leftClick.path),
                        ),
                        _ControlRow(
                          label: 'throw sword',
                          keys: _MouseKeySprite(assetPath: keyboard.rightClick.path),
                        ),
                        _ControlRow(label: 'inventory', keys: PixelKeyCap.action(ActionKey.inventory)),
                        _ControlRow(label: 'pause', keys: PixelKeyCap.action(ActionKey.pause)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: SizedBox(
              width: 220,
              child: PixelButton.text(
                ButtonColor.yellow,
                onTap: closeModal,
                icon: const PixelIcon(UiIcon.close, scale: 3.5),
                text: const PixelText('close', scale: 3.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlRow extends StatelessWidget {
  const _ControlRow({required this.keys, required this.label});

  final Widget keys;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 16,
    children: <Widget>[
      SizedBox(
        width: 120,
        child: Center(child: keys),
      ),
      Expanded(
        child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: PixelText(label, scale: 2.8)),
      ),
    ],
  );
}

class _MouseKeySprite extends StatelessWidget {
  const _MouseKeySprite({required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) => RawImage(
    image: PixelUiScope.of(context).fromCache(removeAssetPrefix(assetPath)),
    width: 64,
    height: 64,
    filterQuality: FilterQuality.none,
  );
}

class _HomeBackgroundGame extends FlameGame<World> {
  _HomeBackgroundGame()
    : super(world: _HomeWorld(), camera: CameraComponent.withFixedResolution(width: 640, height: 360));

  static const String menuOverlayKey = 'home_menu';
  static const String controlsOverlayKey = 'home_controls';
  static const String settingsOverlayKey = 'home_settings';
  static const String levelsOverlayKey = 'home_levels';

  static final List<String> _uiAssets = <String>[
    Assets.images.spritesheets.woodAndPaperUi.smallText.smallText.path,
    Assets.images.spritesheets.woodAndPaperUi.sprites.bigText.path,
    Assets.images.spritesheets.woodAndPaperUi.smallText.smallIcons.path,
    Assets.images.spritesheets.woodAndPaperUi.sprites.greenButton.path,
    Assets.images.spritesheets.woodAndPaperUi.sprites.yellowButton.path,
    Assets.images.spritesheets.woodAndPaperUi.sprites.greenBoard.path,
    Assets.images.spritesheets.woodAndPaperUi.sprites.yellowBoard.path,
    Assets.images.spritesheets.woodAndPaperUi.sprites.yellowPaper.path,
    Assets.images.spritesheets.woodAndPaperUi.sprites.smallBanner.path,
    Assets.images.spritesheets.woodAndPaperUi.sprites.sliders.path,
    Assets.images.spritesheets.treasures.goldenSkull.idle.path,
    ...GameLevels.all.map((GameLevel level) => level.emblem.assetPath).toSet(),
    Assets.images.controllers.keyboard.leftClick.path,
    Assets.images.controllers.keyboard.rightClick.path,
  ];

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    await images.loadAll(_uiAssets.map(removeAssetPrefix).toList());

    camera.viewfinder
      ..anchor = Anchor.center
      ..position = Vector2(320, 192);

    overlays.add(menuOverlayKey);
  }
}

class _HomePropSpec {
  const _HomePropSpec({
    required this.assetPath,
    required this.frames,
    required this.width,
    required this.height,
    this.nativeFacing = HorizontalDirection.right,
    this.grounded = true,
    this.bottomPadding = 0.0,
  });

  final String assetPath;
  final int frames;
  final double width;
  final double height;
  final HorizontalDirection nativeFacing;
  final bool grounded;
  final double bottomPadding;
}

class _HomeWorld extends World {
  static const String _tiledPrefix = 'assets/tiled/';

  static final Map<String, _HomePropSpec> _propSpecs = <String, _HomePropSpec>{
    'player': _HomePropSpec(
      assetPath: Assets.images.spritesheets.captainClownNose.withSword.idle.path,
      frames: 5,
      width: 64,
      height: 40,
      bottomPadding: 8,
    ),
    'crabby': _HomePropSpec(
      assetPath: Assets.images.spritesheets.theCrustyCrew.crabby.idle.path,
      frames: 9,
      width: 72,
      height: 32,
      nativeFacing: HorizontalDirection.left,
      bottomPadding: 3,
    ),
    'fierce-tooth': _HomePropSpec(
      assetPath: Assets.images.spritesheets.theCrustyCrew.fierceTooth.idle.path,
      frames: 8,
      width: 34,
      height: 30,
      nativeFacing: HorizontalDirection.left,
      bottomPadding: 2,
    ),
    'pink-star': _HomePropSpec(
      assetPath: Assets.images.spritesheets.theCrustyCrew.pinkStar.idle.path,
      frames: 8,
      width: 34,
      height: 30,
      nativeFacing: HorizontalDirection.left,
      bottomPadding: 1,
    ),
    'cannon': _HomePropSpec(
      assetPath: Assets.images.spritesheets.traps.cannon.idle.path,
      frames: 1,
      width: 40,
      height: 26,
      nativeFacing: HorizontalDirection.left,
      bottomPadding: 1,
    ),
    'seashell': _HomePropSpec(
      assetPath: Assets.images.spritesheets.traps.seashell.idle.path,
      frames: 1,
      width: 48,
      height: 38,
      nativeFacing: HorizontalDirection.left,
    ),
    'chest': _HomePropSpec(
      assetPath: Assets.images.spritesheets.treasures.chest.idle.path,
      frames: 1,
      width: 32,
      height: 32,
    ),
    'gold-coin': _HomePropSpec(
      assetPath: Assets.images.spritesheets.treasures.coins.gold.path,
      frames: 4,
      width: 16,
      height: 16,
      grounded: false,
    ),
    'silver-coin': _HomePropSpec(
      assetPath: Assets.images.spritesheets.treasures.coins.silver.path,
      frames: 4,
      width: 16,
      height: 16,
      grounded: false,
    ),
    'red-diamond': _HomePropSpec(
      assetPath: Assets.images.spritesheets.treasures.diamonds.red.path,
      frames: 4,
      width: 24,
      height: 24,
      grounded: false,
    ),
    'blue-diamond': _HomePropSpec(
      assetPath: Assets.images.spritesheets.treasures.diamonds.blue.path,
      frames: 4,
      width: 24,
      height: 24,
      grounded: false,
    ),
    'green-diamond': _HomePropSpec(
      assetPath: Assets.images.spritesheets.treasures.diamonds.green.path,
      frames: 4,
      width: 24,
      height: 24,
      grounded: false,
    ),
  };

  final Images _tiledImages = Images(prefix: _tiledPrefix);
  final Images _spriteImages = Images();

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    final TiledComponent<FlameGame<World>> map = await TiledComponent.load(
      removeAssetPrefix(Assets.tiled.home),
      Vector2.all(32),
      useAtlas: false,
      images: _tiledImages,
      prefix: _tiledPrefix,
    );

    add(map);
    await _spawnDecorativeProps(map);
  }

  Future<void> _spawnDecorativeProps(TiledComponent<FlameGame<World>> map) async {
    final ObjectGroup? propsLayer = map.tileMap.getLayer<ObjectGroup>('props');
    if (propsLayer == null) return;

    final List<(TiledObject, _HomePropSpec)> entries = <(TiledObject, _HomePropSpec)>[];
    final Set<String> imageKeys = <String>{};

    for (final TiledObject object in propsLayer.objects) {
      final _HomePropSpec? spec = _propSpecs[object.name];
      if (spec == null) continue;

      entries.add((object, spec));
      imageKeys.add(removeAssetPrefix(spec.assetPath));
    }

    if (imageKeys.isEmpty) return;
    await _spriteImages.loadAll(imageKeys.toList());

    for (final (TiledObject object, _HomePropSpec spec) in entries) {
      final Vector2 textureSize = Vector2(spec.width, spec.height);
      final SpriteAnimation animation = SpriteAnimation.fromFrameData(
        _spriteImages.fromCache(removeAssetPrefix(spec.assetPath)),
        SpriteAnimationData.sequenced(
          amount: spec.frames,
          stepTime: stepTime,
          textureSize: textureSize,
          loop: spec.frames > 1,
        ),
      );

      final Vector2 position = spec.grounded
          ? Vector2(object.x + object.width / 2, object.y + object.height + spec.bottomPadding)
          : Vector2(object.x + object.width / 2, object.y + object.height / 2);

      final SpriteAnimationComponent prop = SpriteAnimationComponent(
        animation: animation,
        position: position,
        size: textureSize,
        anchor: spec.grounded ? Anchor.bottomCenter : Anchor.center,
      );

      final String? facingValue = object.properties.getValue<String>('facing');
      if (facingValue != null) {
        final HorizontalDirection facing = HorizontalDirection.fromString(facingValue);
        if (!facing.isNone && facing != spec.nativeFacing) {
          prop.flipHorizontally();
        }
      }

      add(prop);
    }
  }

  @override
  void onRemove() {
    _tiledImages.clearCache();
    _spriteImages.clearCache();
    super.onRemove();
  }
}
