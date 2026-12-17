// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rss_feed_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RssFeedStatus {

 bool get enabled; String? get key;
/// Create a copy of RssFeedStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RssFeedStatusCopyWith<RssFeedStatus> get copyWith => _$RssFeedStatusCopyWithImpl<RssFeedStatus>(this as RssFeedStatus, _$identity);

  /// Serializes this RssFeedStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RssFeedStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RssFeedStatus&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.key, _this.key) || other.key == _this.key));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RssFeedStatus;
  return Object.hash(runtimeType,_this.enabled,_this.key);
}

@override
String toString() {
  final _this = this as RssFeedStatus;
  return 'RssFeedStatus(enabled: ${_this.enabled}, key: ${_this.key})';
}


}

/// @nodoc
abstract mixin class $RssFeedStatusCopyWith<$Res>  {
  factory $RssFeedStatusCopyWith(RssFeedStatus value, $Res Function(RssFeedStatus) _then) = _$RssFeedStatusCopyWithImpl;
@useResult
$Res call({
 bool enabled, String? key
});




}
/// @nodoc
class _$RssFeedStatusCopyWithImpl<$Res>
    implements $RssFeedStatusCopyWith<$Res> {
  _$RssFeedStatusCopyWithImpl(this._self, this._then);

  final RssFeedStatus _self;
  final $Res Function(RssFeedStatus) _then;

/// Create a copy of RssFeedStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? key = freezed,}) {
  return _then(RssFeedStatus(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RssFeedStatus].
extension RssFeedStatusPatterns on RssFeedStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RssFeedStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RssFeedStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RssFeedStatus value)  $default,){
final _that = this;
switch (_that) {
case _RssFeedStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RssFeedStatus value)?  $default,){
final _that = this;
switch (_that) {
case _RssFeedStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  String? key)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RssFeedStatus() when $default != null:
return $default(_that.enabled,_that.key);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  String? key)  $default,) {final _that = this;
switch (_that) {
case _RssFeedStatus():
return $default(_that.enabled,_that.key);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  String? key)?  $default,) {final _that = this;
switch (_that) {
case _RssFeedStatus() when $default != null:
return $default(_that.enabled,_that.key);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RssFeedStatus implements RssFeedStatus {
  const _RssFeedStatus({this.enabled = false, this.key});
  factory _RssFeedStatus.fromJson(Map<String, dynamic> json) => _$RssFeedStatusFromJson(json);

@override@JsonKey() final  bool enabled;
@override final  String? key;

/// Create a copy of RssFeedStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RssFeedStatusCopyWith<_RssFeedStatus> get copyWith => __$RssFeedStatusCopyWithImpl<_RssFeedStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RssFeedStatusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RssFeedStatus&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.key, key) || other.key == key));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,key);
}

@override
String toString() {
    return 'RssFeedStatus(enabled: $enabled, key: $key)';
}


}

/// @nodoc
abstract mixin class _$RssFeedStatusCopyWith<$Res> implements $RssFeedStatusCopyWith<$Res> {
  factory _$RssFeedStatusCopyWith(_RssFeedStatus value, $Res Function(_RssFeedStatus) _then) = __$RssFeedStatusCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, String? key
});




}
/// @nodoc
class __$RssFeedStatusCopyWithImpl<$Res>
    implements _$RssFeedStatusCopyWith<$Res> {
  __$RssFeedStatusCopyWithImpl(this._self, this._then);

  final _RssFeedStatus _self;
  final $Res Function(_RssFeedStatus) _then;

/// Create a copy of RssFeedStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? key = freezed,}) {
  return _then(_RssFeedStatus(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
