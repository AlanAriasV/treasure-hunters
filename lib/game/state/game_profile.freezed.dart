// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'game_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GameProfileState {

@HiveField(0) int get totalCoins;@HiveField(2) int get totalDiamonds;@HiveField(3) int get healingPotions;@HiveField(4) int get majorHealingPotions;@HiveField(5) int get speedPotions;@HiveField(7) Map<String, LevelRecord> get levelsProgress;
/// Create a copy of GameProfileState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameProfileStateCopyWith<GameProfileState> get copyWith => _$GameProfileStateCopyWithImpl<GameProfileState>(this as GameProfileState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GameProfileState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameProfileState&&(identical(other.totalCoins, _this.totalCoins) || other.totalCoins == _this.totalCoins)&&(identical(other.totalDiamonds, _this.totalDiamonds) || other.totalDiamonds == _this.totalDiamonds)&&(identical(other.healingPotions, _this.healingPotions) || other.healingPotions == _this.healingPotions)&&(identical(other.majorHealingPotions, _this.majorHealingPotions) || other.majorHealingPotions == _this.majorHealingPotions)&&(identical(other.speedPotions, _this.speedPotions) || other.speedPotions == _this.speedPotions)&&const DeepCollectionEquality().equals(other.levelsProgress, _this.levelsProgress));
}


@override
int get hashCode {
  final _this = this as GameProfileState;
  return Object.hash(runtimeType,_this.totalCoins,_this.totalDiamonds,_this.healingPotions,_this.majorHealingPotions,_this.speedPotions,const DeepCollectionEquality().hash(_this.levelsProgress));
}

@override
String toString() {
  final _this = this as GameProfileState;
  return 'GameProfileState(totalCoins: ${_this.totalCoins}, totalDiamonds: ${_this.totalDiamonds}, healingPotions: ${_this.healingPotions}, majorHealingPotions: ${_this.majorHealingPotions}, speedPotions: ${_this.speedPotions}, levelsProgress: ${_this.levelsProgress})';
}


}

/// @nodoc
abstract mixin class $GameProfileStateCopyWith<$Res>  {
  factory $GameProfileStateCopyWith(GameProfileState value, $Res Function(GameProfileState) _then) = _$GameProfileStateCopyWithImpl;
@useResult
$Res call({
@HiveField(0) int totalCoins,@HiveField(2) int totalDiamonds,@HiveField(3) int healingPotions,@HiveField(4) int majorHealingPotions,@HiveField(5) int speedPotions,@HiveField(7) Map<String, LevelRecord> levelsProgress
});




}
/// @nodoc
class _$GameProfileStateCopyWithImpl<$Res>
    implements $GameProfileStateCopyWith<$Res> {
  _$GameProfileStateCopyWithImpl(this._self, this._then);

  final GameProfileState _self;
  final $Res Function(GameProfileState) _then;

/// Create a copy of GameProfileState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalCoins = null,Object? totalDiamonds = null,Object? healingPotions = null,Object? majorHealingPotions = null,Object? speedPotions = null,Object? levelsProgress = null,}) {
  return _then(GameProfileState(
totalCoins: null == totalCoins ? _self.totalCoins : totalCoins // ignore: cast_nullable_to_non_nullable
as int,totalDiamonds: null == totalDiamonds ? _self.totalDiamonds : totalDiamonds // ignore: cast_nullable_to_non_nullable
as int,healingPotions: null == healingPotions ? _self.healingPotions : healingPotions // ignore: cast_nullable_to_non_nullable
as int,majorHealingPotions: null == majorHealingPotions ? _self.majorHealingPotions : majorHealingPotions // ignore: cast_nullable_to_non_nullable
as int,speedPotions: null == speedPotions ? _self.speedPotions : speedPotions // ignore: cast_nullable_to_non_nullable
as int,levelsProgress: null == levelsProgress ? _self.levelsProgress : levelsProgress // ignore: cast_nullable_to_non_nullable
as Map<String, LevelRecord>,
  ));
}

}


/// Adds pattern-matching-related methods to [GameProfileState].
extension GameProfileStatePatterns on GameProfileState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameProfileState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameProfileState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameProfileState value)  $default,){
final _that = this;
switch (_that) {
case _GameProfileState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameProfileState value)?  $default,){
final _that = this;
switch (_that) {
case _GameProfileState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@HiveField(0)  int totalCoins, @HiveField(2)  int totalDiamonds, @HiveField(3)  int healingPotions, @HiveField(4)  int majorHealingPotions, @HiveField(5)  int speedPotions, @HiveField(7)  Map<String, LevelRecord> levelsProgress)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameProfileState() when $default != null:
return $default(_that.totalCoins,_that.totalDiamonds,_that.healingPotions,_that.majorHealingPotions,_that.speedPotions,_that.levelsProgress);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@HiveField(0)  int totalCoins, @HiveField(2)  int totalDiamonds, @HiveField(3)  int healingPotions, @HiveField(4)  int majorHealingPotions, @HiveField(5)  int speedPotions, @HiveField(7)  Map<String, LevelRecord> levelsProgress)  $default,) {final _that = this;
switch (_that) {
case _GameProfileState():
return $default(_that.totalCoins,_that.totalDiamonds,_that.healingPotions,_that.majorHealingPotions,_that.speedPotions,_that.levelsProgress);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@HiveField(0)  int totalCoins, @HiveField(2)  int totalDiamonds, @HiveField(3)  int healingPotions, @HiveField(4)  int majorHealingPotions, @HiveField(5)  int speedPotions, @HiveField(7)  Map<String, LevelRecord> levelsProgress)?  $default,) {final _that = this;
switch (_that) {
case _GameProfileState() when $default != null:
return $default(_that.totalCoins,_that.totalDiamonds,_that.healingPotions,_that.majorHealingPotions,_that.speedPotions,_that.levelsProgress);case _:
  return null;

}
}

}

/// @nodoc


class _GameProfileState implements GameProfileState {
  const _GameProfileState({@HiveField(0) this.totalCoins = 0, @HiveField(2) this.totalDiamonds = 0, @HiveField(3) this.healingPotions = 0, @HiveField(4) this.majorHealingPotions = 0, @HiveField(5) this.speedPotions = 0, @HiveField(7)  Map<String, LevelRecord> levelsProgress = const <String, LevelRecord>{}}): _levelsProgress = levelsProgress;
  

@override@JsonKey()@HiveField(0) final  int totalCoins;
@override@JsonKey()@HiveField(2) final  int totalDiamonds;
@override@JsonKey()@HiveField(3) final  int healingPotions;
@override@JsonKey()@HiveField(4) final  int majorHealingPotions;
@override@JsonKey()@HiveField(5) final  int speedPotions;
 final  Map<String, LevelRecord> _levelsProgress;
@override@JsonKey()@HiveField(7) Map<String, LevelRecord> get levelsProgress {
  if (_levelsProgress is EqualUnmodifiableMapView) return _levelsProgress;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_levelsProgress);
}


/// Create a copy of GameProfileState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameProfileStateCopyWith<_GameProfileState> get copyWith => __$GameProfileStateCopyWithImpl<_GameProfileState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameProfileState&&(identical(other.totalCoins, totalCoins) || other.totalCoins == totalCoins)&&(identical(other.totalDiamonds, totalDiamonds) || other.totalDiamonds == totalDiamonds)&&(identical(other.healingPotions, healingPotions) || other.healingPotions == healingPotions)&&(identical(other.majorHealingPotions, majorHealingPotions) || other.majorHealingPotions == majorHealingPotions)&&(identical(other.speedPotions, speedPotions) || other.speedPotions == speedPotions)&&const DeepCollectionEquality().equals(other.levelsProgress, _levelsProgress));
}


@override
int get hashCode {
    return Object.hash(runtimeType,totalCoins,totalDiamonds,healingPotions,majorHealingPotions,speedPotions,const DeepCollectionEquality().hash(_levelsProgress));
}

@override
String toString() {
    return 'GameProfileState(totalCoins: $totalCoins, totalDiamonds: $totalDiamonds, healingPotions: $healingPotions, majorHealingPotions: $majorHealingPotions, speedPotions: $speedPotions, levelsProgress: $levelsProgress)';
}


}

/// @nodoc
abstract mixin class _$GameProfileStateCopyWith<$Res> implements $GameProfileStateCopyWith<$Res> {
  factory _$GameProfileStateCopyWith(_GameProfileState value, $Res Function(_GameProfileState) _then) = __$GameProfileStateCopyWithImpl;
@override @useResult
$Res call({
@HiveField(0) int totalCoins,@HiveField(2) int totalDiamonds,@HiveField(3) int healingPotions,@HiveField(4) int majorHealingPotions,@HiveField(5) int speedPotions,@HiveField(7) Map<String, LevelRecord> levelsProgress
});




}
/// @nodoc
class __$GameProfileStateCopyWithImpl<$Res>
    implements _$GameProfileStateCopyWith<$Res> {
  __$GameProfileStateCopyWithImpl(this._self, this._then);

  final _GameProfileState _self;
  final $Res Function(_GameProfileState) _then;

/// Create a copy of GameProfileState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalCoins = null,Object? totalDiamonds = null,Object? healingPotions = null,Object? majorHealingPotions = null,Object? speedPotions = null,Object? levelsProgress = null,}) {
  return _then(_GameProfileState(
totalCoins: null == totalCoins ? _self.totalCoins : totalCoins // ignore: cast_nullable_to_non_nullable
as int,totalDiamonds: null == totalDiamonds ? _self.totalDiamonds : totalDiamonds // ignore: cast_nullable_to_non_nullable
as int,healingPotions: null == healingPotions ? _self.healingPotions : healingPotions // ignore: cast_nullable_to_non_nullable
as int,majorHealingPotions: null == majorHealingPotions ? _self.majorHealingPotions : majorHealingPotions // ignore: cast_nullable_to_non_nullable
as int,speedPotions: null == speedPotions ? _self.speedPotions : speedPotions // ignore: cast_nullable_to_non_nullable
as int,levelsProgress: null == levelsProgress ? _self._levelsProgress : levelsProgress // ignore: cast_nullable_to_non_nullable
as Map<String, LevelRecord>,
  ));
}


}

/// @nodoc
mixin _$LevelRecord {

@HiveField(0) bool get completed;@HiveField(1) Set<int> get unlockedSkulls;@HiveField(2) int get bestScore;
/// Create a copy of LevelRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelRecordCopyWith<LevelRecord> get copyWith => _$LevelRecordCopyWithImpl<LevelRecord>(this as LevelRecord, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LevelRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelRecord&&(identical(other.completed, _this.completed) || other.completed == _this.completed)&&const DeepCollectionEquality().equals(other.unlockedSkulls, _this.unlockedSkulls)&&(identical(other.bestScore, _this.bestScore) || other.bestScore == _this.bestScore));
}


@override
int get hashCode {
  final _this = this as LevelRecord;
  return Object.hash(runtimeType,_this.completed,const DeepCollectionEquality().hash(_this.unlockedSkulls),_this.bestScore);
}

@override
String toString() {
  final _this = this as LevelRecord;
  return 'LevelRecord(completed: ${_this.completed}, unlockedSkulls: ${_this.unlockedSkulls}, bestScore: ${_this.bestScore})';
}


}

/// @nodoc
abstract mixin class $LevelRecordCopyWith<$Res>  {
  factory $LevelRecordCopyWith(LevelRecord value, $Res Function(LevelRecord) _then) = _$LevelRecordCopyWithImpl;
@useResult
$Res call({
@HiveField(0) bool completed,@HiveField(1) Set<int> unlockedSkulls,@HiveField(2) int bestScore
});




}
/// @nodoc
class _$LevelRecordCopyWithImpl<$Res>
    implements $LevelRecordCopyWith<$Res> {
  _$LevelRecordCopyWithImpl(this._self, this._then);

  final LevelRecord _self;
  final $Res Function(LevelRecord) _then;

/// Create a copy of LevelRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? completed = null,Object? unlockedSkulls = null,Object? bestScore = null,}) {
  return _then(LevelRecord(
completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,unlockedSkulls: null == unlockedSkulls ? _self.unlockedSkulls : unlockedSkulls // ignore: cast_nullable_to_non_nullable
as Set<int>,bestScore: null == bestScore ? _self.bestScore : bestScore // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [LevelRecord].
extension LevelRecordPatterns on LevelRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LevelRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LevelRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LevelRecord value)  $default,){
final _that = this;
switch (_that) {
case _LevelRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LevelRecord value)?  $default,){
final _that = this;
switch (_that) {
case _LevelRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@HiveField(0)  bool completed, @HiveField(1)  Set<int> unlockedSkulls, @HiveField(2)  int bestScore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelRecord() when $default != null:
return $default(_that.completed,_that.unlockedSkulls,_that.bestScore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@HiveField(0)  bool completed, @HiveField(1)  Set<int> unlockedSkulls, @HiveField(2)  int bestScore)  $default,) {final _that = this;
switch (_that) {
case _LevelRecord():
return $default(_that.completed,_that.unlockedSkulls,_that.bestScore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@HiveField(0)  bool completed, @HiveField(1)  Set<int> unlockedSkulls, @HiveField(2)  int bestScore)?  $default,) {final _that = this;
switch (_that) {
case _LevelRecord() when $default != null:
return $default(_that.completed,_that.unlockedSkulls,_that.bestScore);case _:
  return null;

}
}

}

/// @nodoc


class _LevelRecord implements LevelRecord {
  const _LevelRecord({@HiveField(0) this.completed = false, @HiveField(1)  Set<int> unlockedSkulls = const <int>{}, @HiveField(2) this.bestScore = 0}): _unlockedSkulls = unlockedSkulls;
  

@override@JsonKey()@HiveField(0) final  bool completed;
 final  Set<int> _unlockedSkulls;
@override@JsonKey()@HiveField(1) Set<int> get unlockedSkulls {
  if (_unlockedSkulls is EqualUnmodifiableSetView) return _unlockedSkulls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_unlockedSkulls);
}

@override@JsonKey()@HiveField(2) final  int bestScore;

/// Create a copy of LevelRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelRecordCopyWith<_LevelRecord> get copyWith => __$LevelRecordCopyWithImpl<_LevelRecord>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelRecord&&(identical(other.completed, completed) || other.completed == completed)&&const DeepCollectionEquality().equals(other.unlockedSkulls, _unlockedSkulls)&&(identical(other.bestScore, bestScore) || other.bestScore == bestScore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,completed,const DeepCollectionEquality().hash(_unlockedSkulls),bestScore);
}

@override
String toString() {
    return 'LevelRecord(completed: $completed, unlockedSkulls: $unlockedSkulls, bestScore: $bestScore)';
}


}

/// @nodoc
abstract mixin class _$LevelRecordCopyWith<$Res> implements $LevelRecordCopyWith<$Res> {
  factory _$LevelRecordCopyWith(_LevelRecord value, $Res Function(_LevelRecord) _then) = __$LevelRecordCopyWithImpl;
@override @useResult
$Res call({
@HiveField(0) bool completed,@HiveField(1) Set<int> unlockedSkulls,@HiveField(2) int bestScore
});




}
/// @nodoc
class __$LevelRecordCopyWithImpl<$Res>
    implements _$LevelRecordCopyWith<$Res> {
  __$LevelRecordCopyWithImpl(this._self, this._then);

  final _LevelRecord _self;
  final $Res Function(_LevelRecord) _then;

/// Create a copy of LevelRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? completed = null,Object? unlockedSkulls = null,Object? bestScore = null,}) {
  return _then(_LevelRecord(
completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,unlockedSkulls: null == unlockedSkulls ? _self._unlockedSkulls : unlockedSkulls // ignore: cast_nullable_to_non_nullable
as Set<int>,bestScore: null == bestScore ? _self.bestScore : bestScore // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
