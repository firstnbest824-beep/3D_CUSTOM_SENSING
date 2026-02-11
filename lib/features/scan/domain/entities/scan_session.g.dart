// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scan_session.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ScanStatusAdapter extends TypeAdapter<ScanStatus> {
  @override
  final int typeId = 0;

  @override
  ScanStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ScanStatus.idle;
      case 1:
        return ScanStatus.scanningBefore;
      case 2:
        return ScanStatus.reviewBefore;
      case 3:
        return ScanStatus.scanningAfter;
      case 4:
        return ScanStatus.reviewAfter;
      case 5:
        return ScanStatus.completed;
      default:
        return ScanStatus.idle;
    }
  }

  @override
  void write(BinaryWriter writer, ScanStatus obj) {
    switch (obj) {
      case ScanStatus.idle:
        writer.writeByte(0);
        break;
      case ScanStatus.scanningBefore:
        writer.writeByte(1);
        break;
      case ScanStatus.reviewBefore:
        writer.writeByte(2);
        break;
      case ScanStatus.scanningAfter:
        writer.writeByte(3);
        break;
      case ScanStatus.reviewAfter:
        writer.writeByte(4);
        break;
      case ScanStatus.completed:
        writer.writeByte(5);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScanStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class UploadStatusAdapter extends TypeAdapter<UploadStatus> {
  @override
  final int typeId = 2;

  @override
  UploadStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return UploadStatus.pending;
      case 1:
        return UploadStatus.compressing;
      case 2:
        return UploadStatus.uploading;
      case 3:
        return UploadStatus.completed;
      case 4:
        return UploadStatus.failed;
      default:
        return UploadStatus.pending;
    }
  }

  @override
  void write(BinaryWriter writer, UploadStatus obj) {
    switch (obj) {
      case UploadStatus.pending:
        writer.writeByte(0);
        break;
      case UploadStatus.compressing:
        writer.writeByte(1);
        break;
      case UploadStatus.uploading:
        writer.writeByte(2);
        break;
      case UploadStatus.completed:
        writer.writeByte(3);
        break;
      case UploadStatus.failed:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UploadStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ScanSessionImplAdapter extends TypeAdapter<_$ScanSessionImpl> {
  @override
  final int typeId = 1;

  @override
  _$ScanSessionImpl read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return _$ScanSessionImpl(
      id: fields[0] as String,
      createdAt: fields[1] as DateTime,
      beforePhotos: (fields[2] as List).cast<String>(),
      afterPhotos: (fields[3] as List).cast<String>(),
      status: fields[4] as ScanStatus,
      latitude: fields[5] as double?,
      longitude: fields[6] as double?,
      uploadStatus: fields[7] as UploadStatus,
      uploadProgress: fields[8] as double,
    );
  }

  @override
  void write(BinaryWriter writer, _$ScanSessionImpl obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.status)
      ..writeByte(5)
      ..write(obj.latitude)
      ..writeByte(6)
      ..write(obj.longitude)
      ..writeByte(7)
      ..write(obj.uploadStatus)
      ..writeByte(8)
      ..write(obj.uploadProgress)
      ..writeByte(2)
      ..write(obj.beforePhotos)
      ..writeByte(3)
      ..write(obj.afterPhotos);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScanSessionImplAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ScanSessionImpl _$$ScanSessionImplFromJson(Map<String, dynamic> json) =>
    _$ScanSessionImpl(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      beforePhotos: (json['beforePhotos'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      afterPhotos: (json['afterPhotos'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      status: $enumDecodeNullable(_$ScanStatusEnumMap, json['status']) ??
          ScanStatus.idle,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      uploadStatus:
          $enumDecodeNullable(_$UploadStatusEnumMap, json['uploadStatus']) ??
              UploadStatus.pending,
      uploadProgress: (json['uploadProgress'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$ScanSessionImplToJson(_$ScanSessionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'createdAt': instance.createdAt.toIso8601String(),
      'beforePhotos': instance.beforePhotos,
      'afterPhotos': instance.afterPhotos,
      'status': _$ScanStatusEnumMap[instance.status]!,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'uploadStatus': _$UploadStatusEnumMap[instance.uploadStatus]!,
      'uploadProgress': instance.uploadProgress,
    };

const _$ScanStatusEnumMap = {
  ScanStatus.idle: 'idle',
  ScanStatus.scanningBefore: 'scanningBefore',
  ScanStatus.reviewBefore: 'reviewBefore',
  ScanStatus.scanningAfter: 'scanningAfter',
  ScanStatus.reviewAfter: 'reviewAfter',
  ScanStatus.completed: 'completed',
};

const _$UploadStatusEnumMap = {
  UploadStatus.pending: 'pending',
  UploadStatus.compressing: 'compressing',
  UploadStatus.uploading: 'uploading',
  UploadStatus.completed: 'completed',
  UploadStatus.failed: 'failed',
};
