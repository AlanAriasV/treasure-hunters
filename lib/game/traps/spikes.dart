import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flame_tiled/flame_tiled.dart';

import 'package:treasure_hunters/core/core.dart';
import 'package:treasure_hunters/game/game.dart';

typedef _BatchSlot = ({int handle, double drawWidth});

enum _SpikesState {
  hidden(<int>[0]),
  warning(<int>[1, 2, 3, 4]),
  extending(<int>[5, 6]),
  extended(<int>[7]),
  retracting(<int>[8, 9, 10]);

  const _SpikesState(this.frames);

  final List<int> frames;

  _SpikesState get next => switch (this) {
    _SpikesState.hidden => _SpikesState.warning,
    _SpikesState.warning => _SpikesState.extending,
    _SpikesState.extending => _SpikesState.extended,
    _SpikesState.extended => _SpikesState.retracting,
    _SpikesState.retracting => _SpikesState.hidden,
  };
}

class Spikes extends PositionComponent
    with HasGameReference<TreasureHuntersGame>, RiverpodMixin, GameAudioMixin, Trap, HazardMixin {
  Spikes({required super.position, Vector2? size, this.retractable = true, this.initialDelay = 0.0})
    : super(size: size ?? Vector2.all(_tileSize));

  factory Spikes.fromTiled(TiledObject object) {
    final CustomProperties props = object.properties;
    return Spikes(
      position: object.position,
      size: object.size,
      retractable: props.getValue<bool>('retractable') ?? true,
      initialDelay: props.getValue<double>('initialDelay') ?? 0.0,
    );
  }

  static const double _tileSize = 32.0;
  static const double _framePadding = 1.0;
  static const double _frameStride = _tileSize + _framePadding * 2;
  static const double _damage = 20.0;

  static const double _hiddenDuration = 2.0;
  static const double _warningStepTime = 0.08;
  static const double _warningHoldDuration = 0.75;
  static const double _extendStepTime = 0.05;
  static const double _extendedDuration = 1.8;
  static const double _retractStepTime = 0.18;

  final bool retractable;
  final double initialDelay;

  late final RectangleHitbox hitbox = RectangleHitbox(
    position: Vector2.zero(),
    size: Vector2.zero(),
    collisionType: CollisionType.inactive,
  );
  late final SpriteBatch _batch;
  final List<_BatchSlot> _slots = <_BatchSlot>[];
  final ui.Paint _paint = ui.Paint()..filterQuality = ui.FilterQuality.none;

  late _SpikesState _state = retractable ? _SpikesState.hidden : _SpikesState.extended;
  int _localFrameIndex = 0;
  late int _currentAtlasFrame = _state.frames.first;
  double _frameTimer = 0.0;
  late double _initialDelayRemaining = initialDelay;

  @override
  double get contactDamage => _damage;

  @override
  bool get isHazardActive => !isPeacefulIdle && _hitboxHeightForFrame(_currentAtlasFrame) != null;

  @override
  void enterIdleMode() {
    super.enterIdleMode();
    if (retractable) {
      _state = _SpikesState.hidden;
      _localFrameIndex = 0;
      _frameTimer = 0.0;
      _applyAtlasFrame(_state.frames.first);
    }
  }

  $AssetsAudiosSfxTrapsSpikesGen get _sfx => Assets.audios.sfx.traps.spikes;

  @protected
  @override
  List<String> get sfxPool => _sfx.values;

  static double? _hitboxHeightForFrame(int atlasFrame) => switch (atlasFrame) {
    5 => 12.0,
    6 || 7 => 20.0,
    8 => 14.0,
    _ => null,
  };

  @override
  void onLoad() {
    super.onLoad();

    _loadAtlas();
    add(hitbox);
    _syncHitbox();
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isPeacefulIdle || !retractable || !isWithinActiveArea) return;

    double stepDt = dt;
    if (_initialDelayRemaining > 0) {
      _initialDelayRemaining -= stepDt;
      if (_initialDelayRemaining > 0) return;
      stepDt = -_initialDelayRemaining;
      _initialDelayRemaining = 0.0;
    }

    final _SpikesState previousState = _state;
    _frameTimer += stepDt;
    while (true) {
      final double currentStepDuration = _currentStepDuration();
      if (_frameTimer < currentStepDuration) break;

      _frameTimer -= currentStepDuration;
      _localFrameIndex++;

      if (_localFrameIndex >= _state.frames.length) {
        _state = _state.next;
        _localFrameIndex = 0;
      }
    }

    if (_state != previousState) _playStateSfx(_state);
    _applyAtlasFrame(_state.frames[_localFrameIndex]);
  }

  void _playStateSfx(_SpikesState state) {
    if (!isWithinActiveArea) return;

    switch (state) {
      case _SpikesState.warning:
        playSfx(_sfx.warning);
      case _SpikesState.extending:
        playSfx(_sfx.extend);
      case _SpikesState.retracting:
        playSfx(_sfx.retract);
      case _SpikesState.hidden:
      case _SpikesState.extended:
        break;
    }
  }

  @override
  void render(ui.Canvas canvas) {
    super.render(canvas);
    _batch.render(canvas, paint: _paint);
  }

  double _currentStepDuration() => switch (_state) {
    _SpikesState.hidden => _hiddenDuration,
    _SpikesState.warning => _localFrameIndex == _state.frames.length - 1 ? _warningHoldDuration : _warningStepTime,
    _SpikesState.extending => _extendStepTime,
    _SpikesState.extended => _extendedDuration,
    _SpikesState.retracting => _retractStepTime,
  };

  void _loadAtlas() {
    final ui.Image image = game.images.fromCache(
      removeAssetPrefix(Assets.images.spritesheets.traps.spikes.spikes.path),
    );
    _batch = SpriteBatch(image);

    final double srcX = _srcXFor(_currentAtlasFrame);
    final double offsetY = size.y - _tileSize;

    for (double x = 0; x < size.x; x += _tileSize) {
      final double drawWidth = (size.x - x).clamp(0.0, _tileSize);
      final int handle = _batch.add(
        source: ui.Rect.fromLTWH(srcX, 0, drawWidth, _tileSize),
        offset: Vector2(x, offsetY),
      );
      _slots.add((handle: handle, drawWidth: drawWidth));
    }
  }

  void _applyAtlasFrame(int atlasFrame) {
    if (_currentAtlasFrame == atlasFrame) return;
    _currentAtlasFrame = atlasFrame;

    final double srcX = _srcXFor(atlasFrame);
    for (final _BatchSlot slot in _slots) {
      _batch.replace(slot.handle, source: ui.Rect.fromLTWH(srcX, 0, slot.drawWidth, _tileSize));
    }

    _syncHitbox();
  }

  double _srcXFor(int atlasFrame) => atlasFrame * _frameStride + _framePadding;

  void _syncHitbox() {
    final double? activeHeight = _hitboxHeightForFrame(_currentAtlasFrame);
    if (activeHeight == null) {
      hitbox.collisionType = CollisionType.inactive;
      return;
    }

    hitbox
      ..collisionType = CollisionType.passive
      ..position.setValues(2, size.y - activeHeight)
      ..size.setValues((size.x - 4).clamp(1.0, size.x), activeHeight);
  }
}
