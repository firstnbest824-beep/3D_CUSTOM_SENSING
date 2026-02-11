// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scan_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ScanSession _$ScanSessionFromJson(Map<String, dynamic> json) {
  return _ScanSession.fromJson(json);
}

/// @nodoc
mixin _$ScanSession {
  @HiveField(0)
  String get id => throw _privateConstructorUsedError;
  @HiveField(1)
  DateTime get createdAt => throw _privateConstructorUsedError;
  @HiveField(2)
  List<String> get beforePhotos => throw _privateConstructorUsedError;
  @HiveField(3)
  List<String> get afterPhotos => throw _privateConstructorUsedError;
  @HiveField(4)
  ScanStatus get status => throw _privateConstructorUsedError;
  @HiveField(5)
  double? get latitude => throw _privateConstructorUsedError;
  @HiveField(6)
  double? get longitude => throw _privateConstructorUsedError;
  @HiveField(7)
  UploadStatus get uploadStatus => throw _privateConstructorUsedError;
  @HiveField(8)
  double get uploadProgress => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ScanSessionCopyWith<ScanSession> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ScanSessionCopyWith<$Res> {
  factory $ScanSessionCopyWith(
          ScanSession value, $Res Function(ScanSession) then) =
      _$ScanSessionCopyWithImpl<$Res, ScanSession>;
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) DateTime createdAt,
      @HiveField(2) List<String> beforePhotos,
      @HiveField(3) List<String> afterPhotos,
      @HiveField(4) ScanStatus status,
      @HiveField(5) double? latitude,
      @HiveField(6) double? longitude,
      @HiveField(7) UploadStatus uploadStatus,
      @HiveField(8) double uploadProgress});
}

/// @nodoc
class _$ScanSessionCopyWithImpl<$Res, $Val extends ScanSession>
    implements $ScanSessionCopyWith<$Res> {
  _$ScanSessionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? createdAt = null,
    Object? beforePhotos = null,
    Object? afterPhotos = null,
    Object? status = null,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? uploadStatus = null,
    Object? uploadProgress = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      beforePhotos: null == beforePhotos
          ? _value.beforePhotos
          : beforePhotos // ignore: cast_nullable_to_non_nullable
              as List<String>,
      afterPhotos: null == afterPhotos
          ? _value.afterPhotos
          : afterPhotos // ignore: cast_nullable_to_non_nullable
              as List<String>,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as ScanStatus,
      latitude: freezed == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double?,
      longitude: freezed == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double?,
      uploadStatus: null == uploadStatus
          ? _value.uploadStatus
          : uploadStatus // ignore: cast_nullable_to_non_nullable
              as UploadStatus,
      uploadProgress: null == uploadProgress
          ? _value.uploadProgress
          : uploadProgress // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ScanSessionImplCopyWith<$Res>
    implements $ScanSessionCopyWith<$Res> {
  factory _$$ScanSessionImplCopyWith(
          _$ScanSessionImpl value, $Res Function(_$ScanSessionImpl) then) =
      __$$ScanSessionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) DateTime createdAt,
      @HiveField(2) List<String> beforePhotos,
      @HiveField(3) List<String> afterPhotos,
      @HiveField(4) ScanStatus status,
      @HiveField(5) double? latitude,
      @HiveField(6) double? longitude,
      @HiveField(7) UploadStatus uploadStatus,
      @HiveField(8) double uploadProgress});
}

/// @nodoc
class __$$ScanSessionImplCopyWithImpl<$Res>
    extends _$ScanSessionCopyWithImpl<$Res, _$ScanSessionImpl>
    implements _$$ScanSessionImplCopyWith<$Res> {
  __$$ScanSessionImplCopyWithImpl(
      _$ScanSessionImpl _value, $Res Function(_$ScanSessionImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? createdAt = null,
    Object? beforePhotos = null,
    Object? afterPhotos = null,
    Object? status = null,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? uploadStatus = null,
    Object? uploadProgress = null,
  }) {
    return _then(_$ScanSessionImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      beforePhotos: null == beforePhotos
          ? _value._beforePhotos
          : beforePhotos // ignore: cast_nullable_to_non_nullable
              as List<String>,
      afterPhotos: null == afterPhotos
          ? _value._afterPhotos
          : afterPhotos // ignore: cast_nullable_to_non_nullable
              as List<String>,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as ScanStatus,
      latitude: freezed == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double?,
      longitude: freezed == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double?,
      uploadStatus: null == uploadStatus
          ? _value.uploadStatus
          : uploadStatus // ignore: cast_nullable_to_non_nullable
              as UploadStatus,
      uploadProgress: null == uploadProgress
          ? _value.uploadProgress
          : uploadProgress // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
@HiveType(typeId: 1)
class _$ScanSessionImpl implements _ScanSession {
  const _$ScanSessionImpl(
      {@HiveField(0) required this.id,
      @HiveField(1) required this.createdAt,
      @HiveField(2) final List<String> beforePhotos = const [],
      @HiveField(3) final List<String> afterPhotos = const [],
      @HiveField(4) this.status = ScanStatus.idle,
      @HiveField(5) this.latitude,
      @HiveField(6) this.longitude,
      @HiveField(7) this.uploadStatus = UploadStatus.pending,
      @HiveField(8) this.uploadProgress = 0.0})
      : _beforePhotos = beforePhotos,
        _afterPhotos = afterPhotos;

  factory _$ScanSessionImpl.fromJson(Map<String, dynamic> json) =>
      _$$ScanSessionImplFromJson(json);

  @override
  @HiveField(0)
  final String id;
  @override
  @HiveField(1)
  final DateTime createdAt;
  final List<String> _beforePhotos;
  @override
  @JsonKey()
  @HiveField(2)
  List<String> get beforePhotos {
    if (_beforePhotos is EqualUnmodifiableListView) return _beforePhotos;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_beforePhotos);
  }

  final List<String> _afterPhotos;
  @override
  @JsonKey()
  @HiveField(3)
  List<String> get afterPhotos {
    if (_afterPhotos is EqualUnmodifiableListView) return _afterPhotos;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_afterPhotos);
  }

  @override
  @JsonKey()
  @HiveField(4)
  final ScanStatus status;
  @override
  @HiveField(5)
  final double? latitude;
  @override
  @HiveField(6)
  final double? longitude;
  @override
  @JsonKey()
  @HiveField(7)
  final UploadStatus uploadStatus;
  @override
  @JsonKey()
  @HiveField(8)
  final double uploadProgress;

  @override
  String toString() {
    return 'ScanSession(id: $id, createdAt: $createdAt, beforePhotos: $beforePhotos, afterPhotos: $afterPhotos, status: $status, latitude: $latitude, longitude: $longitude, uploadStatus: $uploadStatus, uploadProgress: $uploadProgress)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ScanSessionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            const DeepCollectionEquality()
                .equals(other._beforePhotos, _beforePhotos) &&
            const DeepCollectionEquality()
                .equals(other._afterPhotos, _afterPhotos) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.uploadStatus, uploadStatus) ||
                other.uploadStatus == uploadStatus) &&
            (identical(other.uploadProgress, uploadProgress) ||
                other.uploadProgress == uploadProgress));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      createdAt,
      const DeepCollectionEquality().hash(_beforePhotos),
      const DeepCollectionEquality().hash(_afterPhotos),
      status,
      latitude,
      longitude,
      uploadStatus,
      uploadProgress);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ScanSessionImplCopyWith<_$ScanSessionImpl> get copyWith =>
      __$$ScanSessionImplCopyWithImpl<_$ScanSessionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ScanSessionImplToJson(
      this,
    );
  }
}

abstract class _ScanSession implements ScanSession {
  const factory _ScanSession(
      {@HiveField(0) required final String id,
      @HiveField(1) required final DateTime createdAt,
      @HiveField(2) final List<String> beforePhotos,
      @HiveField(3) final List<String> afterPhotos,
      @HiveField(4) final ScanStatus status,
      @HiveField(5) final double? latitude,
      @HiveField(6) final double? longitude,
      @HiveField(7) final UploadStatus uploadStatus,
      @HiveField(8) final double uploadProgress}) = _$ScanSessionImpl;

  factory _ScanSession.fromJson(Map<String, dynamic> json) =
      _$ScanSessionImpl.fromJson;

  @override
  @HiveField(0)
  String get id;
  @override
  @HiveField(1)
  DateTime get createdAt;
  @override
  @HiveField(2)
  List<String> get beforePhotos;
  @override
  @HiveField(3)
  List<String> get afterPhotos;
  @override
  @HiveField(4)
  ScanStatus get status;
  @override
  @HiveField(5)
  double? get latitude;
  @override
  @HiveField(6)
  double? get longitude;
  @override
  @HiveField(7)
  UploadStatus get uploadStatus;
  @override
  @HiveField(8)
  double get uploadProgress;
  @override
  @JsonKey(ignore: true)
  _$$ScanSessionImplCopyWith<_$ScanSessionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
