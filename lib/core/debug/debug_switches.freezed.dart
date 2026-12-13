// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debug_switches.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DebugSwitchesState {

 bool get failNextLoad; bool get failNextSave; bool get emptyNextLoad;
/// Create a copy of DebugSwitchesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebugSwitchesStateCopyWith<DebugSwitchesState> get copyWith => _$DebugSwitchesStateCopyWithImpl<DebugSwitchesState>(this as DebugSwitchesState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebugSwitchesState&&(identical(other.failNextLoad, failNextLoad) || other.failNextLoad == failNextLoad)&&(identical(other.failNextSave, failNextSave) || other.failNextSave == failNextSave)&&(identical(other.emptyNextLoad, emptyNextLoad) || other.emptyNextLoad == emptyNextLoad));
}


@override
int get hashCode => Object.hash(runtimeType,failNextLoad,failNextSave,emptyNextLoad);

@override
String toString() {
  return 'DebugSwitchesState(failNextLoad: $failNextLoad, failNextSave: $failNextSave, emptyNextLoad: $emptyNextLoad)';
}


}

/// @nodoc
abstract mixin class $DebugSwitchesStateCopyWith<$Res>  {
  factory $DebugSwitchesStateCopyWith(DebugSwitchesState value, $Res Function(DebugSwitchesState) _then) = _$DebugSwitchesStateCopyWithImpl;
@useResult
$Res call({
 bool failNextLoad, bool failNextSave, bool emptyNextLoad
});




}
/// @nodoc
class _$DebugSwitchesStateCopyWithImpl<$Res>
    implements $DebugSwitchesStateCopyWith<$Res> {
  _$DebugSwitchesStateCopyWithImpl(this._self, this._then);

  final DebugSwitchesState _self;
  final $Res Function(DebugSwitchesState) _then;

/// Create a copy of DebugSwitchesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? failNextLoad = null,Object? failNextSave = null,Object? emptyNextLoad = null,}) {
  return _then(DebugSwitchesState(
failNextLoad: null == failNextLoad ? _self.failNextLoad : failNextLoad // ignore: cast_nullable_to_non_nullable
as bool,failNextSave: null == failNextSave ? _self.failNextSave : failNextSave // ignore: cast_nullable_to_non_nullable
as bool,emptyNextLoad: null == emptyNextLoad ? _self.emptyNextLoad : emptyNextLoad // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DebugSwitchesState].
extension DebugSwitchesStatePatterns on DebugSwitchesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DebugSwitchesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DebugSwitchesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DebugSwitchesState value)  $default,){
final _that = this;
switch (_that) {
case _DebugSwitchesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DebugSwitchesState value)?  $default,){
final _that = this;
switch (_that) {
case _DebugSwitchesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool failNextLoad,  bool failNextSave,  bool emptyNextLoad)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DebugSwitchesState() when $default != null:
return $default(_that.failNextLoad,_that.failNextSave,_that.emptyNextLoad);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool failNextLoad,  bool failNextSave,  bool emptyNextLoad)  $default,) {final _that = this;
switch (_that) {
case _DebugSwitchesState():
return $default(_that.failNextLoad,_that.failNextSave,_that.emptyNextLoad);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool failNextLoad,  bool failNextSave,  bool emptyNextLoad)?  $default,) {final _that = this;
switch (_that) {
case _DebugSwitchesState() when $default != null:
return $default(_that.failNextLoad,_that.failNextSave,_that.emptyNextLoad);case _:
  return null;

}
}

}

/// @nodoc


class _DebugSwitchesState implements DebugSwitchesState {
  const _DebugSwitchesState({this.failNextLoad = false, this.failNextSave = false, this.emptyNextLoad = false});
  

@override@JsonKey() final  bool failNextLoad;
@override@JsonKey() final  bool failNextSave;
@override@JsonKey() final  bool emptyNextLoad;

/// Create a copy of DebugSwitchesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebugSwitchesStateCopyWith<_DebugSwitchesState> get copyWith => __$DebugSwitchesStateCopyWithImpl<_DebugSwitchesState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DebugSwitchesState&&(identical(other.failNextLoad, failNextLoad) || other.failNextLoad == failNextLoad)&&(identical(other.failNextSave, failNextSave) || other.failNextSave == failNextSave)&&(identical(other.emptyNextLoad, emptyNextLoad) || other.emptyNextLoad == emptyNextLoad));
}


@override
int get hashCode => Object.hash(runtimeType,failNextLoad,failNextSave,emptyNextLoad);

@override
String toString() {
  return 'DebugSwitchesState(failNextLoad: $failNextLoad, failNextSave: $failNextSave, emptyNextLoad: $emptyNextLoad)';
}


}

/// @nodoc
abstract mixin class _$DebugSwitchesStateCopyWith<$Res> implements $DebugSwitchesStateCopyWith<$Res> {
  factory _$DebugSwitchesStateCopyWith(_DebugSwitchesState value, $Res Function(_DebugSwitchesState) _then) = __$DebugSwitchesStateCopyWithImpl;
@override @useResult
$Res call({
 bool failNextLoad, bool failNextSave, bool emptyNextLoad
});




}
/// @nodoc
class __$DebugSwitchesStateCopyWithImpl<$Res>
    implements _$DebugSwitchesStateCopyWith<$Res> {
  __$DebugSwitchesStateCopyWithImpl(this._self, this._then);

  final _DebugSwitchesState _self;
  final $Res Function(_DebugSwitchesState) _then;

/// Create a copy of DebugSwitchesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? failNextLoad = null,Object? failNextSave = null,Object? emptyNextLoad = null,}) {
  return _then(_DebugSwitchesState(
failNextLoad: null == failNextLoad ? _self.failNextLoad : failNextLoad // ignore: cast_nullable_to_non_nullable
as bool,failNextSave: null == failNextSave ? _self.failNextSave : failNextSave // ignore: cast_nullable_to_non_nullable
as bool,emptyNextLoad: null == emptyNextLoad ? _self.emptyNextLoad : emptyNextLoad // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
