// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rss_feed.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RssFeedSettingsState {

 bool get loading; RssFeedStatus? get status; dynamic get error; StackTrace? get stackTrace;
/// Create a copy of RssFeedSettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RssFeedSettingsStateCopyWith<RssFeedSettingsState> get copyWith => _$RssFeedSettingsStateCopyWithImpl<RssFeedSettingsState>(this as RssFeedSettingsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RssFeedSettingsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RssFeedSettingsState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.error, _this.error)&&(identical(other.stackTrace, _this.stackTrace) || other.stackTrace == _this.stackTrace));
}


@override
int get hashCode {
  final _this = this as RssFeedSettingsState;
  return Object.hash(runtimeType,_this.loading,_this.status,const DeepCollectionEquality().hash(_this.error),_this.stackTrace);
}

@override
String toString() {
  final _this = this as RssFeedSettingsState;
  return 'RssFeedSettingsState(loading: ${_this.loading}, status: ${_this.status}, error: ${_this.error}, stackTrace: ${_this.stackTrace})';
}


}

/// @nodoc
abstract mixin class $RssFeedSettingsStateCopyWith<$Res>  {
  factory $RssFeedSettingsStateCopyWith(RssFeedSettingsState value, $Res Function(RssFeedSettingsState) _then) = _$RssFeedSettingsStateCopyWithImpl;
@useResult
$Res call({
 bool loading, RssFeedStatus? status, dynamic error, StackTrace? stackTrace
});


$RssFeedStatusCopyWith<$Res>? get status;

}
/// @nodoc
class _$RssFeedSettingsStateCopyWithImpl<$Res>
    implements $RssFeedSettingsStateCopyWith<$Res> {
  _$RssFeedSettingsStateCopyWithImpl(this._self, this._then);

  final RssFeedSettingsState _self;
  final $Res Function(RssFeedSettingsState) _then;

/// Create a copy of RssFeedSettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? status = freezed,Object? error = freezed,Object? stackTrace = freezed,}) {
  return _then(RssFeedSettingsState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RssFeedStatus?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as dynamic,stackTrace: freezed == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace?,
  ));
}
/// Create a copy of RssFeedSettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RssFeedStatusCopyWith<$Res>? get status {
    if (_self.status == null) {
    return null;
  }

  return $RssFeedStatusCopyWith<$Res>(_self.status!, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}


/// Adds pattern-matching-related methods to [RssFeedSettingsState].
extension RssFeedSettingsStatePatterns on RssFeedSettingsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RssFeedSettingsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RssFeedSettingsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RssFeedSettingsState value)  $default,){
final _that = this;
switch (_that) {
case _RssFeedSettingsState():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RssFeedSettingsState value)?  $default,){
final _that = this;
switch (_that) {
case _RssFeedSettingsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  RssFeedStatus? status,  dynamic error,  StackTrace? stackTrace)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RssFeedSettingsState() when $default != null:
return $default(_that.loading,_that.status,_that.error,_that.stackTrace);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  RssFeedStatus? status,  dynamic error,  StackTrace? stackTrace)  $default,) {final _that = this;
switch (_that) {
case _RssFeedSettingsState():
return $default(_that.loading,_that.status,_that.error,_that.stackTrace);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  RssFeedStatus? status,  dynamic error,  StackTrace? stackTrace)?  $default,) {final _that = this;
switch (_that) {
case _RssFeedSettingsState() when $default != null:
return $default(_that.loading,_that.status,_that.error,_that.stackTrace);case _:
  return null;

}
}

}

/// @nodoc


class _RssFeedSettingsState extends RssFeedSettingsState implements WithError {
  const _RssFeedSettingsState({this.loading = true, this.status, this.error, this.stackTrace}): super._();
  

@override@JsonKey() final  bool loading;
@override final  RssFeedStatus? status;
@override final  dynamic error;
@override final  StackTrace? stackTrace;

/// Create a copy of RssFeedSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RssFeedSettingsStateCopyWith<_RssFeedSettingsState> get copyWith => __$RssFeedSettingsStateCopyWithImpl<_RssFeedSettingsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RssFeedSettingsState&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.stackTrace, stackTrace) || other.stackTrace == stackTrace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,status,const DeepCollectionEquality().hash(error),stackTrace);
}

@override
String toString() {
    return 'RssFeedSettingsState(loading: $loading, status: $status, error: $error, stackTrace: $stackTrace)';
}


}

/// @nodoc
abstract mixin class _$RssFeedSettingsStateCopyWith<$Res> implements $RssFeedSettingsStateCopyWith<$Res> {
  factory _$RssFeedSettingsStateCopyWith(_RssFeedSettingsState value, $Res Function(_RssFeedSettingsState) _then) = __$RssFeedSettingsStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, RssFeedStatus? status, dynamic error, StackTrace? stackTrace
});


@override $RssFeedStatusCopyWith<$Res>? get status;

}
/// @nodoc
class __$RssFeedSettingsStateCopyWithImpl<$Res>
    implements _$RssFeedSettingsStateCopyWith<$Res> {
  __$RssFeedSettingsStateCopyWithImpl(this._self, this._then);

  final _RssFeedSettingsState _self;
  final $Res Function(_RssFeedSettingsState) _then;

/// Create a copy of RssFeedSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? status = freezed,Object? error = freezed,Object? stackTrace = freezed,}) {
  return _then(_RssFeedSettingsState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RssFeedStatus?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as dynamic,stackTrace: freezed == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace?,
  ));
}

/// Create a copy of RssFeedSettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RssFeedStatusCopyWith<$Res>? get status {
    if (_self.status == null) {
    return null;
  }

  return $RssFeedStatusCopyWith<$Res>(_self.status!, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}

// dart format on
