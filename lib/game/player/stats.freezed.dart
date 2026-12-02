// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CaptainClownNoseStatsState {

 double get life; double get speedMultiplier;
/// Create a copy of CaptainClownNoseStatsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaptainClownNoseStatsStateCopyWith<CaptainClownNoseStatsState> get copyWith => _$CaptainClownNoseStatsStateCopyWithImpl<CaptainClownNoseStatsState>(this as CaptainClownNoseStatsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CaptainClownNoseStatsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CaptainClownNoseStatsState&&(identical(other.life, _this.life) || other.life == _this.life)&&(identical(other.speedMultiplier, _this.speedMultiplier) || other.speedMultiplier == _this.speedMultiplier));
}


@override
int get hashCode {
  final _this = this as CaptainClownNoseStatsState;
  return Object.hash(runtimeType,_this.life,_this.speedMultiplier);
}

@override
String toString() {
  final _this = this as CaptainClownNoseStatsState;
  return 'CaptainClownNoseStatsState(life: ${_this.life}, speedMultiplier: ${_this.speedMultiplier})';
}


}

/// @nodoc
abstract mixin class $CaptainClownNoseStatsStateCopyWith<$Res>  {
  factory $CaptainClownNoseStatsStateCopyWith(CaptainClownNoseStatsState value, $Res Function(CaptainClownNoseStatsState) _then) = _$CaptainClownNoseStatsStateCopyWithImpl;
@useResult
$Res call({
 double life, double speedMultiplier
});




}
/// @nodoc
class _$CaptainClownNoseStatsStateCopyWithImpl<$Res>
    implements $CaptainClownNoseStatsStateCopyWith<$Res> {
  _$CaptainClownNoseStatsStateCopyWithImpl(this._self, this._then);

  final CaptainClownNoseStatsState _self;
  final $Res Function(CaptainClownNoseStatsState) _then;

/// Create a copy of CaptainClownNoseStatsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? life = null,Object? speedMultiplier = null,}) {
  return _then(CaptainClownNoseStatsState(
life: null == life ? _self.life : life // ignore: cast_nullable_to_non_nullable
as double,speedMultiplier: null == speedMultiplier ? _self.speedMultiplier : speedMultiplier // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [CaptainClownNoseStatsState].
extension CaptainClownNoseStatsStatePatterns on CaptainClownNoseStatsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CaptainClownNoseStatsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CaptainClownNoseStatsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CaptainClownNoseStatsState value)  $default,){
final _that = this;
switch (_that) {
case _CaptainClownNoseStatsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CaptainClownNoseStatsState value)?  $default,){
final _that = this;
switch (_that) {
case _CaptainClownNoseStatsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double life,  double speedMultiplier)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CaptainClownNoseStatsState() when $default != null:
return $default(_that.life,_that.speedMultiplier);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double life,  double speedMultiplier)  $default,) {final _that = this;
switch (_that) {
case _CaptainClownNoseStatsState():
return $default(_that.life,_that.speedMultiplier);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double life,  double speedMultiplier)?  $default,) {final _that = this;
switch (_that) {
case _CaptainClownNoseStatsState() when $default != null:
return $default(_that.life,_that.speedMultiplier);case _:
  return null;

}
}

}

/// @nodoc


class _CaptainClownNoseStatsState implements CaptainClownNoseStatsState {
  const _CaptainClownNoseStatsState({this.life = CaptainClownNoseStatsState.maxLife, this.speedMultiplier = 1.0});
  

@override@JsonKey() final  double life;
@override@JsonKey() final  double speedMultiplier;

/// Create a copy of CaptainClownNoseStatsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CaptainClownNoseStatsStateCopyWith<_CaptainClownNoseStatsState> get copyWith => __$CaptainClownNoseStatsStateCopyWithImpl<_CaptainClownNoseStatsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CaptainClownNoseStatsState&&(identical(other.life, life) || other.life == life)&&(identical(other.speedMultiplier, speedMultiplier) || other.speedMultiplier == speedMultiplier));
}


@override
int get hashCode {
    return Object.hash(runtimeType,life,speedMultiplier);
}

@override
String toString() {
    return 'CaptainClownNoseStatsState(life: $life, speedMultiplier: $speedMultiplier)';
}


}

/// @nodoc
abstract mixin class _$CaptainClownNoseStatsStateCopyWith<$Res> implements $CaptainClownNoseStatsStateCopyWith<$Res> {
  factory _$CaptainClownNoseStatsStateCopyWith(_CaptainClownNoseStatsState value, $Res Function(_CaptainClownNoseStatsState) _then) = __$CaptainClownNoseStatsStateCopyWithImpl;
@override @useResult
$Res call({
 double life, double speedMultiplier
});




}
/// @nodoc
class __$CaptainClownNoseStatsStateCopyWithImpl<$Res>
    implements _$CaptainClownNoseStatsStateCopyWith<$Res> {
  __$CaptainClownNoseStatsStateCopyWithImpl(this._self, this._then);

  final _CaptainClownNoseStatsState _self;
  final $Res Function(_CaptainClownNoseStatsState) _then;

/// Create a copy of CaptainClownNoseStatsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? life = null,Object? speedMultiplier = null,}) {
  return _then(_CaptainClownNoseStatsState(
life: null == life ? _self.life : life // ignore: cast_nullable_to_non_nullable
as double,speedMultiplier: null == speedMultiplier ? _self.speedMultiplier : speedMultiplier // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
