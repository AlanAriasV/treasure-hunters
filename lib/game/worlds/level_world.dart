import 'dart:async';

import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/experimental.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

abstract class LevelWorld extends World
    with HasGameReference<TreasureHuntersGame>, TapCallbacks, SecondaryTapCallbacks, RiverpodMixin, GameAudioMixin {
  static const String _tiledPrefix = 'assets/tiled/';

  late final TiledComponent<FlameGame<World>> tiledMap;
  late final CaptainClownNose player;
  final Images _tiledImages = Images(prefix: _tiledPrefix);
  final List<CollisionBlock> collisionBlocks = <CollisionBlock>[];
  int _playersLayerIndex = 0;
  bool _hasSpawnedPlayer = false;

  String get id;
  String get tmxPath;
  String get bgmPath;
  LevelWorld clone();

  @override
  Future<void> onLoad() async {
    super.onLoad();

    await _loadMaps();
    ref.read(levelSessionProvider.notifier).startLevel(id);
    _spawnAllObjects();
    _setupCamera();
    playBgm(bgmPath);
  }

  @override
  void onRemove() {
    _tiledImages.clearCache();
    super.onRemove();
  }

  @override
  void update(double dt) {
    super.update(dt);

    final double outOfBoundsY = mapSize.y + 64;
    for (final Component child in children.toList()) {
      if (child is Enemy && child.position.y > outOfBoundsY) {
        child.removeFromParent();
      }
    }
  }

  void setEntitiesToIdle() {
    if (_hasSpawnedPlayer) player.enterIdleMode();

    for (final Component child in children.toList()) {
      if (child is Enemy) {
        child.enterIdleMode();
      } else if (child is Trap) {
        child.enterIdleMode();
      } else if (child is ProjectileMixin && child.isProjectileActive) {
        child.destroyProjectile();
      }
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!game.paused && !ref.read(isLevelCompletedProvider)) player.attack();
  }

  @override
  void onSecondaryTapDown(SecondaryTapDownEvent event) {
    if (!game.paused && !ref.read(isLevelCompletedProvider)) player.throwSword();
  }

  Future<void> _loadMaps() async {
    tiledMap = await TiledComponent.load(
      tmxPath,
      Vector2.all(32),
      useAtlas: false,
      images: _tiledImages,
      prefix: _tiledPrefix,
    );

    final List<Layer> layers = tiledMap.tileMap.map.layers;
    _playersLayerIndex = _resolvePlayersLayerIndex(layers);

    final List<({Set<int> indices, int priority})> visualRuns = <({Set<int> indices, int priority})>[];
    List<int> currentRun = <int>[];

    for (int i = 0; i < layers.length; i++) {
      final Layer layer = layers[i];
      if (layer is TileLayer || layer is ImageLayer) {
        if (layer.visible) currentRun.add(i);
      } else if (currentRun.isNotEmpty) {
        visualRuns.add((indices: currentRun.toSet(), priority: currentRun.last - _playersLayerIndex));
        currentRun = <int>[];
      }
    }
    if (currentRun.isNotEmpty) {
      visualRuns.add((indices: currentRun.toSet(), priority: currentRun.last - _playersLayerIndex));
    }

    if (visualRuns.isEmpty) {
      add(tiledMap);
      return;
    }

    final List<TiledComponent<FlameGame<World>>> extraSlices = visualRuns.length > 1
        ? await Future.wait<TiledComponent<FlameGame<World>>>(
            List<Future<TiledComponent<FlameGame<World>>>>.generate(
              visualRuns.length - 1,
              (_) => TiledComponent.load(
                tmxPath,
                Vector2.all(32),
                useAtlas: false,
                images: _tiledImages,
                prefix: _tiledPrefix,
              ),
            ),
          )
        : <TiledComponent<FlameGame<World>>>[];

    for (int r = 0; r < visualRuns.length; r++) {
      final ({Set<int> indices, int priority}) run = visualRuns[r];
      final TiledComponent<FlameGame<World>> slice = r == 0 ? tiledMap : extraSlices[r - 1];
      slice.priority = run.priority;

      for (int i = 0; i < layers.length; i++) {
        final Layer layer = layers[i];
        if (layer is TileLayer || layer is ImageLayer) {
          slice.tileMap.setLayerVisibility(i, visible: run.indices.contains(i));
        }
      }

      add(slice);
    }
  }

  int _resolvePlayersLayerIndex(List<Layer> layers) {
    final int byName = layers.indexWhere(
      (Layer l) => l.name.toLowerCase() == 'players' || l.name.toLowerCase() == 'player',
    );
    if (byName != -1) return byName;

    final int byPlayerObject = layers.indexWhere(
      (Layer l) => l is ObjectGroup && l.objects.any((TiledObject o) => o.class_ == 'player'),
    );
    return byPlayerObject != -1 ? byPlayerObject : 0;
  }

  void _spawnAllObjects() {
    final List<Layer> layers = tiledMap.tileMap.map.layers;

    for (int i = 0; i < layers.length; i++) {
      final Layer layer = layers[i];
      if (layer is! ObjectGroup) continue;

      final int layerPriority = i - _playersLayerIndex;
      for (final TiledObject object in layer.objects) {
        _spawnObject(object, layer.name, priority: layerPriority);
      }
    }

    if (!_hasSpawnedPlayer) _spawnPlayer(Vector2(224.0, 416.0));
  }

  void _spawnObject(TiledObject object, String layerName, {required int priority}) {
    switch (object.class_) {
      case 'terrain':
        final CollisionBlock block = CollisionBlock(
          position: object.position,
          size: object.size,
          isPlatform: object.properties.getValue<bool>('isPlatform') ?? false,
        )..priority = priority;
        collisionBlocks.add(block);
        add(block);
        break;
      case 'player':
        _spawnPlayer(object.position, priority: priority);
        break;
      case 'enemy':
        final Enemy? enemy = Enemy.fromTiled(object);
        if (enemy != null) {
          enemy.priority = priority;
          add(enemy);
        }
        break;
      case 'trap':
        final Trap trap = Trap.fromTiled(object)..priority = priority;
        add(trap);
        break;
      case 'destructible':
        final Destructible destructible = Destructible.fromTiled(object)..priority = priority;
        add(destructible);
        break;
      case 'treasure':
        final Treasure treasure = Treasure.fromTiled(object)..priority = priority;
        add(treasure);
        break;
      case 'item':
        final Item item = Item.fromTiled(object)..priority = priority;
        add(item);
        break;
      default:
        if (layerName == 'players' || object.name == 'player' || object.name == 'spawn') {
          _spawnPlayer(object.position, priority: priority);
        }
    }
  }

  void _spawnPlayer(Vector2 position, {int priority = 0}) {
    if (_hasSpawnedPlayer) return;
    _hasSpawnedPlayer = true;

    player = CaptainClownNose(position: position..add(Vector2.all(16)))..priority = priority;
    add(player);

    game.overlays.add(LifeBar.overlayKey);
  }

  Vector2 get mapSize => Vector2(
    tiledMap.tileMap.map.width * tiledMap.tileMap.map.tileWidth.toDouble(),
    tiledMap.tileMap.map.height * tiledMap.tileMap.map.tileHeight.toDouble(),
  );

  void _setupCamera() {
    game.camera.follow(player, snap: true);

    game.camera.setBounds(Rectangle.fromLTWH(0, 0, mapSize.x, mapSize.y), considerViewport: true);
  }
}
