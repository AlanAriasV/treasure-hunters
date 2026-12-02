// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'level_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LevelSessionState {

 String get levelId; int get coins; int get diamonds; Set<int> get alreadyUnlockedSkulls; Set<int> get collectedSkulls; int get healingPotions; int get majorHealingPotions; int get speedPotions; bool get hasSword; bool get hasChestKey; bool get isLevelCompleted;
/// Create a copy of LevelSessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelSessionStateCopyWith<LevelSessionState> get copyWith => _$LevelSessionStateCopyWithImpl<LevelSessionState>(this as LevelSessionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LevelSessionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelSessionState&&(identical(other.levelId, _this.levelId) || other.levelId == _this.levelId)&&(identical(other.coins, _this.coins) || other.coins == _this.coins)&&(identical(other.diamonds, _this.diamonds) || other.diamonds == _this.diamonds)&&const DeepCollectionEquality().equals(other.alreadyUnlockedSkulls, _this.alreadyUnlockedSkulls)&&const DeepCollectionEquality().equals(other.collectedSkulls, _this.collectedSkulls)&&(identical(other.healingPotions, _this.healingPotions) || other.healingPotions == _this.healingPotions)&&(identical(other.majorHealingPotions, _this.majorHealingPotions) || other.majorHealingPotions == _this.majorHealingPotions)&&(identical(other.speedPotions, _this.speedPotions) || other.speedPotions == _this.speedPotions)&&(identical(other.hasSword, _this.hasSword) || other.hasSword == _this.hasSword)&&(identical(other.hasChestKey, _this.hasChestKey) || other.hasChestKey == _this.hasChestKey)&&(identical(other.isLevelCompleted, _this.isLevelCompleted) || other.isLevelCompleted == _this.isLevelCompleted));
}


@override
int get hashCode {
  final _this = this as LevelSessionState;
  return Object.hash(runtimeType,_this.levelId,_this.coins,_this.diamonds,const DeepCollectionEquality().hash(_this.alreadyUnlockedSkulls),const DeepCollectionEquality().hash(_this.collectedSkulls),_this.healingPotions,_this.majorHealingPotions,_this.speedPotions,_this.hasSword,_this.hasChestKey,_this.isLevelCompleted);
}

@override
String toString() {
  final _this = this as LevelSessionState;
  return 'LevelSessionState(levelId: ${_this.levelId}, coins: ${_this.coins}, diamonds: ${_this.diamonds}, alreadyUnlockedSkulls: ${_this.alreadyUnlockedSkulls}, collectedSkulls: ${_this.collectedSkulls}, healingPotions: ${_this.healingPotions}, majorHealingPotions: ${_this.majorHealingPotions}, speedPotions: ${_this.speedPotions}, hasSword: ${_this.hasSword}, hasChestKey: ${_this.hasChestKey}, isLevelCompleted: ${_this.isLevelCompleted})';
}


}

/// @nodoc
abstract mixin class $LevelSessionStateCopyWith<$Res>  {
  factory $LevelSessionStateCopyWith(LevelSessionState value, $Res Function(LevelSessionState) _then) = _$LevelSessionStateCopyWithImpl;
@useResult
$Res call({
 String levelId, int coins, int diamonds, Set<int> alreadyUnlockedSkulls, Set<int> collectedSkulls, int healingPotions, int majorHealingPotions, int speedPotions, bool hasSword, bool hasChestKey, bool isLevelCompleted
});




}
/// @nodoc
class _$LevelSessionStateCopyWithImpl<$Res>
    implements $LevelSessionStateCopyWith<$Res> {
  _$LevelSessionStateCopyWithImpl(this._self, this._then);

  final LevelSessionState _self;
  final $Res Function(LevelSessionState) _then;

/// Create a copy of LevelSessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? levelId = null,Object? coins = null,Object? diamonds = null,Object? alreadyUnlockedSkulls = null,Object? collectedSkulls = null,Object? healingPotions = null,Object? majorHealingPotions = null,Object? speedPotions = null,Object? hasSword = null,Object? hasChestKey = null,Object? isLevelCompleted = null,}) {
  return _then(LevelSessionState(
levelId: null == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as String,coins: null == coins ? _self.coins : coins // ignore: cast_nullable_to_non_nullable
as int,diamonds: null == diamonds ? _self.diamonds : diamonds // ignore: cast_nullable_to_non_nullable
as int,alreadyUnlockedSkulls: null == alreadyUnlockedSkulls ? _self.alreadyUnlockedSkulls : alreadyUnlockedSkulls // ignore: cast_nullable_to_non_nullable
as Set<int>,collectedSkulls: null == collectedSkulls ? _self.collectedSkulls : collectedSkulls // ignore: cast_nullable_to_non_nullable
as Set<int>,healingPotions: null == healingPotions ? _self.healingPotions : healingPotions // ignore: cast_nullable_to_non_nullable
as int,majorHealingPotions: null == majorHealingPotions ? _self.majorHealingPotions : majorHealingPotions // ignore: cast_nullable_to_non_nullable
as int,speedPotions: null == speedPotions ? _self.speedPotions : speedPotions // ignore: cast_nullable_to_non_nullable
as int,hasSword: null == hasSword ? _self.hasSword : hasSword // ignore: cast_nullable_to_non_nullable
as bool,hasChestKey: null == hasChestKey ? _self.hasChestKey : hasChestKey // ignore: cast_nullable_to_non_nullable
as bool,isLevelCompleted: null == isLevelCompleted ? _self.isLevelCompleted : isLevelCompleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [LevelSessionState].
extension LevelSessionStatePatterns on LevelSessionState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LevelSessionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LevelSessionState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LevelSessionState value)  $default,){
final _that = this;
switch (_that) {
case _LevelSessionState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LevelSessionState value)?  $default,){
final _that = this;
switch (_that) {
case _LevelSessionState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String levelId,  int coins,  int diamonds,  Set<int> alreadyUnlockedSkulls,  Set<int> collectedSkulls,  int healingPotions,  int majorHealingPotions,  int speedPotions,  bool hasSword,  bool hasChestKey,  bool isLevelCompleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelSessionState() when $default != null:
return $default(_that.levelId,_that.coins,_that.diamonds,_that.alreadyUnlockedSkulls,_that.collectedSkulls,_that.healingPotions,_that.majorHealingPotions,_that.speedPotions,_that.hasSword,_that.hasChestKey,_that.isLevelCompleted);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String levelId,  int coins,  int diamonds,  Set<int> alreadyUnlockedSkulls,  Set<int> collectedSkulls,  int healingPotions,  int majorHealingPotions,  int speedPotions,  bool hasSword,  bool hasChestKey,  bool isLevelCompleted)  $default,) {final _that = this;
switch (_that) {
case _LevelSessionState():
return $default(_that.levelId,_that.coins,_that.diamonds,_that.alreadyUnlockedSkulls,_that.collectedSkulls,_that.healingPotions,_that.majorHealingPotions,_that.speedPotions,_that.hasSword,_that.hasChestKey,_that.isLevelCompleted);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String levelId,  int coins,  int diamonds,  Set<int> alreadyUnlockedSkulls,  Set<int> collectedSkulls,  int healingPotions,  int majorHealingPotions,  int speedPotions,  bool hasSword,  bool hasChestKey,  bool isLevelCompleted)?  $default,) {final _that = this;
switch (_that) {
case _LevelSessionState() when $default != null:
return $default(_that.levelId,_that.coins,_that.diamonds,_that.alreadyUnlockedSkulls,_that.collectedSkulls,_that.healingPotions,_that.majorHealingPotions,_that.speedPotions,_that.hasSword,_that.hasChestKey,_that.isLevelCompleted);case _:
  return null;

}
}

}

/// @nodoc


class _LevelSessionState implements LevelSessionState {
  const _LevelSessionState({this.levelId = '', this.coins = 0, this.diamonds = 0,  Set<int> alreadyUnlockedSkulls = const <int>{},  Set<int> collectedSkulls = const <int>{}, this.healingPotions = 0, this.majorHealingPotions = 0, this.speedPotions = 0, this.hasSword = true, this.hasChestKey = false, this.isLevelCompleted = false}): _alreadyUnlockedSkulls = alreadyUnlockedSkulls,_collectedSkulls = collectedSkulls;
  

@override@JsonKey() final  String levelId;
@override@JsonKey() final  int coins;
@override@JsonKey() final  int diamonds;
 final  Set<int> _alreadyUnlockedSkulls;
@override@JsonKey() Set<int> get alreadyUnlockedSkulls {
  if (_alreadyUnlockedSkulls is EqualUnmodifiableSetView) return _alreadyUnlockedSkulls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_alreadyUnlockedSkulls);
}

 final  Set<int> _collectedSkulls;
@override@JsonKey() Set<int> get collectedSkulls {
  if (_collectedSkulls is EqualUnmodifiableSetView) return _collectedSkulls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_collectedSkulls);
}

@override@JsonKey() final  int healingPotions;
@override@JsonKey() final  int majorHealingPotions;
@override@JsonKey() final  int speedPotions;
@override@JsonKey() final  bool hasSword;
@override@JsonKey() final  bool hasChestKey;
@override@JsonKey() final  bool isLevelCompleted;

/// Create a copy of LevelSessionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelSessionStateCopyWith<_LevelSessionState> get copyWith => __$LevelSessionStateCopyWithImpl<_LevelSessionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelSessionState&&(identical(other.levelId, levelId) || other.levelId == levelId)&&(identical(other.coins, coins) || other.coins == coins)&&(identical(other.diamonds, diamonds) || other.diamonds == diamonds)&&const DeepCollectionEquality().equals(other.alreadyUnlockedSkulls, _alreadyUnlockedSkulls)&&const DeepCollectionEquality().equals(other.collectedSkulls, _collectedSkulls)&&(identical(other.healingPotions, healingPotions) || other.healingPotions == healingPotions)&&(identical(other.majorHealingPotions, majorHealingPotions) || other.majorHealingPotions == majorHealingPotions)&&(identical(other.speedPotions, speedPotions) || other.speedPotions == speedPotions)&&(identical(other.hasSword, hasSword) || other.hasSword == hasSword)&&(identical(other.hasChestKey, hasChestKey) || other.hasChestKey == hasChestKey)&&(identical(other.isLevelCompleted, isLevelCompleted) || other.isLevelCompleted == isLevelCompleted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,levelId,coins,diamonds,const DeepCollectionEquality().hash(_alreadyUnlockedSkulls),const DeepCollectionEquality().hash(_collectedSkulls),healingPotions,majorHealingPotions,speedPotions,hasSword,hasChestKey,isLevelCompleted);
}

@override
String toString() {
    return 'LevelSessionState(levelId: $levelId, coins: $coins, diamonds: $diamonds, alreadyUnlockedSkulls: $alreadyUnlockedSkulls, collectedSkulls: $collectedSkulls, healingPotions: $healingPotions, majorHealingPotions: $majorHealingPotions, speedPotions: $speedPotions, hasSword: $hasSword, hasChestKey: $hasChestKey, isLevelCompleted: $isLevelCompleted)';
}


}

/// @nodoc
abstract mixin class _$LevelSessionStateCopyWith<$Res> implements $LevelSessionStateCopyWith<$Res> {
  factory _$LevelSessionStateCopyWith(_LevelSessionState value, $Res Function(_LevelSessionState) _then) = __$LevelSessionStateCopyWithImpl;
@override @useResult
$Res call({
 String levelId, int coins, int diamonds, Set<int> alreadyUnlockedSkulls, Set<int> collectedSkulls, int healingPotions, int majorHealingPotions, int speedPotions, bool hasSword, bool hasChestKey, bool isLevelCompleted
});




}
/// @nodoc
class __$LevelSessionStateCopyWithImpl<$Res>
    implements _$LevelSessionStateCopyWith<$Res> {
  __$LevelSessionStateCopyWithImpl(this._self, this._then);

  final _LevelSessionState _self;
  final $Res Function(_LevelSessionState) _then;

/// Create a copy of LevelSessionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? levelId = null,Object? coins = null,Object? diamonds = null,Object? alreadyUnlockedSkulls = null,Object? collectedSkulls = null,Object? healingPotions = null,Object? majorHealingPotions = null,Object? speedPotions = null,Object? hasSword = null,Object? hasChestKey = null,Object? isLevelCompleted = null,}) {
  return _then(_LevelSessionState(
levelId: null == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as String,coins: null == coins ? _self.coins : coins // ignore: cast_nullable_to_non_nullable
as int,diamonds: null == diamonds ? _self.diamonds : diamonds // ignore: cast_nullable_to_non_nullable
as int,alreadyUnlockedSkulls: null == alreadyUnlockedSkulls ? _self._alreadyUnlockedSkulls : alreadyUnlockedSkulls // ignore: cast_nullable_to_non_nullable
as Set<int>,collectedSkulls: null == collectedSkulls ? _self._collectedSkulls : collectedSkulls // ignore: cast_nullable_to_non_nullable
as Set<int>,healingPotions: null == healingPotions ? _self.healingPotions : healingPotions // ignore: cast_nullable_to_non_nullable
as int,majorHealingPotions: null == majorHealingPotions ? _self.majorHealingPotions : majorHealingPotions // ignore: cast_nullable_to_non_nullable
as int,speedPotions: null == speedPotions ? _self.speedPotions : speedPotions // ignore: cast_nullable_to_non_nullable
as int,hasSword: null == hasSword ? _self.hasSword : hasSword // ignore: cast_nullable_to_non_nullable
as bool,hasChestKey: null == hasChestKey ? _self.hasChestKey : hasChestKey // ignore: cast_nullable_to_non_nullable
as bool,isLevelCompleted: null == isLevelCompleted ? _self.isLevelCompleted : isLevelCompleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
