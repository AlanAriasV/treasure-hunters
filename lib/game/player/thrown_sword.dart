part of 'captain_clown_nose.dart';

enum _ThrownSwordState {
  embedded,
  idle,
  spinning;

  bool get isEmbedded => this == embedded;
  bool get isIdle => this == idle;
  bool get isSpinning => this == spinning;
}

class _ThrownSword extends SpriteAnimationGroupComponent<_ThrownSwordState>
    with
        HasGameReference<TreasureHuntersGame>,
        CollisionCallbacks,
        KeyboardHandler,
        PhysicsMixin,
        RiverpodMixin,
        GameAudioMixin {
  new({required super.position, required this.direction}) : super(size: Vector2.all(20), anchor: Anchor.center);

  static const double _speed = 280.0;
  static const double _dropHorizontalSpeed = 55.0;
  static const double _dropHopVelocity = -130.0;
  static const double _spinningStepTime = 0.06;
  static const double _maxDistance = 240.0;

  ShapeHitbox? _hitbox;
  CaptainClownNose? _playerInRange;
  final HorizontalDirection direction;
  double _traveledDistance = 0.0;
  double _dropDirection = 0.0;

  @override
  double get movementSpeed => _dropHorizontalSpeed;
  late final ControllerKeyTooltip pickupTooltip = ControllerKeyTooltip(
    actionKey: ActionKey.interaction,
    position: Vector2(size.x / 2, -5),
    isVisible: false,
  );

  $AssetsAudiosSfxPlayerSwordGen get _sfx => Assets.audios.sfx.player.sword;
  @protected
  @override
  List<String> get sfxPool => <String>[..._sfx.values, Assets.audios.sfx.items.pickup.common];

  void _setHitbox(ShapeHitbox hitbox) {
    _hitbox?.removeFromParent();
    _hitbox = hitbox;
    add(hitbox);
  }

  @override
  void onLoad() {
    super.onLoad();

    _loadAnimations();
    _setHitbox(CircleHitbox(radius: 8, anchor: Anchor.center, position: size / 2));
    add(pickupTooltip);

    if (direction.isLeft) flipHorizontallyAroundCenter();
  }

  @override
  void update(double dt) {
    super.update(dt);

    _updatePosition(dt);
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    final _ThrownSwordState state = current!;

    if (state.isSpinning) {
      if (other is CollisionBlock && !other.isPlatform) {
        final Rect blockRect = other.toAbsoluteRect();
        final bool hitsWallFace = position.y > blockRect.top + 2 && position.y < blockRect.bottom - 2;
        if (!hitsWallFace) return;

        final double wallEdgeX = direction.isRight ? blockRect.left : blockRect.right;

        final double embedDepth = size.x * 0.3;
        position.x = wallEdgeX - direction.value * (size.x / 2 - embedDepth);

        current = _ThrownSwordState.embedded;
        _setHitbox(
          RectangleHitbox(
            size: Vector2(size.x * 0.7, size.y * 0.4),
            position: Vector2(0, size.y * 0.4),
            collisionType: CollisionType.passive,
          ),
        );
        playSfx(Assets.audios.sfx.player.sword.embedded);
      } else if (other is ProjectileMixin && other.isProjectileActive) {
        if (other.isDestructible) other.destroyProjectile();
        _dropToIdle(bounceBack: true);
      } else if (other is DamageableMixin) {
        other.takeDamage(1);
        _dropToIdle(bounceBack: true);
      }

      return;
    }

    if (other is CaptainClownNose) {
      if (state.isEmbedded) {
        final Rect playerRect = other.hitbox.toAbsoluteRect();
        final Rect swordRect = _hitbox!.toAbsoluteRect();
        final bool landedOnTop = other.velocity.y > 0 && playerRect.bottom <= swordRect.bottom + 4;

        if (landedOnTop) {
          other.bounce(strength: 1.25);
          animationTicker?.reset();
          playSfx(_sfx.bounce);
          return;
        }
      }

      _playerInRange = other;
      _showPickupKey();
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);

    if (current!.isSpinning) return;

    if (other is CaptainClownNose) {
      _playerInRange = null;
      _hidePickupKey();
    }
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (_playerInRange != null && ActionKey.interaction.isJustPressed(event)) {
      _playerInRange!.hasSword = true;
      removeFromParent();
      playSfx(Assets.audios.sfx.items.pickup.common);
      return false;
    }

    return super.onKeyEvent(event, keysPressed);
  }

  void _loadAnimations() {
    final $AssetsImagesSpritesheetsCaptainClownNoseSwordGen sword = Assets.images.spritesheets.captainClownNose.sword;

    animations = <_ThrownSwordState, SpriteAnimation>{
      _ThrownSwordState.embedded: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(sword.embedded.path)),
        SpriteAnimationData.sequenced(amount: 4, stepTime: stepTime, textureSize: Vector2.all(20), loop: false),
      ),
      _ThrownSwordState.idle: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(sword.idle.path)),
        SpriteAnimationData.sequenced(amount: 8, stepTime: stepTime, textureSize: Vector2.all(20)),
      ),
      _ThrownSwordState.spinning: SpriteAnimation.fromFrameData(
        game.images.fromCache(removeAssetPrefix(sword.spinning.path)),
        SpriteAnimationData.sequenced(amount: 4, stepTime: _spinningStepTime, textureSize: Vector2.all(20)),
      ),
    };

    current = _ThrownSwordState.spinning;
  }

  void _updatePosition(double dt) {
    final _ThrownSwordState state = current!;

    if (state.isSpinning) {
      final double delta = _speed * dt;
      position.x += direction.value * delta;
      _traveledDistance += delta;

      if (_traveledDistance >= _maxDistance) _dropToIdle();
    } else if (state.isIdle && !isOnGround && (_hitbox?.isMounted ?? false)) {
      updatePhysics(dt: dt, horizontalMovement: _dropDirection, hitbox: _hitbox!);
    }

    _checkOutOfBounds();
  }

  void _dropToIdle({bool bounceBack = false}) {
    current = _ThrownSwordState.idle;
    _dropDirection = (bounceBack ? -direction.value : direction.value).toDouble();
    velocity.setValues(_dropDirection * _dropHorizontalSpeed, _dropHopVelocity);
    _setHitbox(
      RectangleHitbox(
        size: Vector2(size.x * 0.9, size.y * 0.45),
        position: Vector2(size.x * 0.05, size.y * 0.3),
        collisionType: CollisionType.passive,
      ),
    );
    playSfx(_sfx.drop);
  }

  void _checkOutOfBounds() {
    final LevelWorld? world = parent is LevelWorld ? parent as LevelWorld : findParent<LevelWorld>();
    if (world == null) return;

    final Vector2 bounds = world.mapSize;
    final bool isOutOfBounds = position.y - size.y > bounds.y || position.x < -size.x || position.x > bounds.x + size.x;

    if (isOutOfBounds) {
      world.player.hasSword = true;
      removeFromParent();
    }
  }

  void _showPickupKey() => pickupTooltip.isVisible = true;
  void _hidePickupKey() => pickupTooltip.isVisible = false;
}
