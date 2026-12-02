part of 'captain_clown_nose.dart';

SpriteAnimation _createAnimation(
  Images images, {
  required String path,
  required int amount,
  required Vector2 textureSize,
  bool loop = true,
}) => SpriteAnimation.fromFrameData(
  images.fromCache(removeAssetPrefix(path)),
  SpriteAnimationData.sequenced(amount: amount, stepTime: stepTime, textureSize: textureSize, loop: loop),
);

typedef CaptainClownNoseAnimations = ({
  Map<CaptainClownNoseState, SpriteAnimation> withSword,
  Map<CaptainClownNoseState, SpriteAnimation> withoutSword,
});

CaptainClownNoseAnimations _loadAnimations(Images images) {
  final $AssetsImagesSpritesheetsCaptainClownNoseWithSwordGen withSword =
      Assets.images.spritesheets.captainClownNose.withSword;
  final $AssetsImagesSpritesheetsCaptainClownNoseWithoutSwordGen withoutSword =
      Assets.images.spritesheets.captainClownNose.withoutSword;
  final Vector2 textureSize = Vector2(64, 40);

  final SpriteAnimation deadHit = _createAnimation(
    images,
    path: withoutSword.deadHit.path,
    amount: 4,
    textureSize: textureSize,
    loop: false,
  );
  final SpriteAnimation deadGround = _createAnimation(
    images,
    path: withoutSword.deadGround.path,
    amount: 4,
    textureSize: textureSize,
    loop: false,
  );

  return (
    withoutSword: <CaptainClownNoseState, SpriteAnimation>{
      CaptainClownNoseState.idle: _createAnimation(
        images,
        path: withoutSword.idle.path,
        amount: 5,
        textureSize: textureSize,
      ),
      CaptainClownNoseState.running: _createAnimation(
        images,
        path: withoutSword.run.path,
        amount: 6,
        textureSize: textureSize,
      ),
      CaptainClownNoseState.jumping: _createAnimation(
        images,
        path: withoutSword.jump.path,
        amount: 3,
        textureSize: textureSize,
        loop: false,
      ),
      CaptainClownNoseState.falling: _createAnimation(
        images,
        path: withoutSword.fall.path,
        amount: 1,
        textureSize: textureSize,
      ),
      CaptainClownNoseState.ground: _createAnimation(
        images,
        path: withoutSword.ground.path,
        amount: 2,
        textureSize: textureSize,
        loop: false,
      ),
      CaptainClownNoseState.hit: _createAnimation(
        images,
        path: withoutSword.hit.path,
        amount: 4,
        textureSize: textureSize,
        loop: false,
      ),
      CaptainClownNoseState.deadHit: deadHit,
      CaptainClownNoseState.deadGround: deadGround,
    },
    withSword: <CaptainClownNoseState, SpriteAnimation>{
      CaptainClownNoseState.idle: _createAnimation(
        images,
        path: withSword.idle.path,
        amount: 5,
        textureSize: textureSize,
      ),
      CaptainClownNoseState.running: _createAnimation(
        images,
        path: withSword.run.path,
        amount: 6,
        textureSize: textureSize,
      ),
      CaptainClownNoseState.jumping: _createAnimation(
        images,
        path: withSword.jump.path,
        amount: 3,
        textureSize: textureSize,
        loop: false,
      ),
      CaptainClownNoseState.falling: _createAnimation(
        images,
        path: withSword.fall.path,
        amount: 1,
        textureSize: textureSize,
      ),
      CaptainClownNoseState.ground: _createAnimation(
        images,
        path: withSword.ground.path,
        amount: 2,
        textureSize: textureSize,
        loop: false,
      ),
      CaptainClownNoseState.hit: _createAnimation(
        images,
        path: withSword.hit.path,
        amount: 4,
        textureSize: textureSize,
        loop: false,
      ),
      CaptainClownNoseState.deadHit: deadHit,
      CaptainClownNoseState.deadGround: deadGround,
      CaptainClownNoseState.attack1: _createAnimation(
        images,
        path: withSword.attack1.path,
        amount: 3,
        textureSize: textureSize,
        loop: false,
      ),
      CaptainClownNoseState.attack2: _createAnimation(
        images,
        path: withSword.attack2.path,
        amount: 3,
        textureSize: textureSize,
        loop: false,
      ),
      CaptainClownNoseState.attack3: _createAnimation(
        images,
        path: withSword.attack3.path,
        amount: 3,
        textureSize: textureSize,
        loop: false,
      ),
      CaptainClownNoseState.airAttack1: _createAnimation(
        images,
        path: withSword.airAttack1.path,
        amount: 3,
        textureSize: textureSize,
        loop: false,
      ),
      CaptainClownNoseState.airAttack2: _createAnimation(
        images,
        path: withSword.airAttack2.path,
        amount: 3,
        textureSize: textureSize,
        loop: false,
      ),
      CaptainClownNoseState.throwSword: _createAnimation(
        images,
        path: withSword.throwSword.path,
        amount: 3,
        textureSize: textureSize,
        loop: false,
      ),
    },
  );
}
