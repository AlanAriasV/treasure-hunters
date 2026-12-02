part of 'captain_clown_nose.dart';

enum _DustParticle { ground, jump, run }

class _DustParticleEffect extends SpriteAnimationComponent with HasGameReference<TreasureHuntersGame> {
  _DustParticleEffect({required this.type, required Vector2 position, this.flipped = false})
    : super(position: position, size: Vector2(52, 20), anchor: Anchor.bottomCenter, removeOnFinish: true);

  final _DustParticle type;
  final bool flipped;

  @override
  void onLoad() {
    super.onLoad();

    final $AssetsImagesSpritesheetsCaptainClownNoseDustParticlesGen dustParticles =
        Assets.images.spritesheets.captainClownNose.dustParticles;

    final (String path, int amount) = switch (type) {
      _DustParticle.ground => (dustParticles.ground.path, 5),
      _DustParticle.jump => (dustParticles.jump.path, 6),
      _DustParticle.run => (dustParticles.run.path, 5),
    };

    animation = SpriteAnimation.fromFrameData(
      game.images.fromCache(removeAssetPrefix(path)),
      SpriteAnimationData.sequenced(amount: amount, stepTime: stepTime, textureSize: Vector2(52, 20), loop: false),
    );

    if (flipped) flipHorizontallyAroundCenter();
  }
}
