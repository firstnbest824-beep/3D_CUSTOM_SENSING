import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'scan_session.freezed.dart';
part 'scan_session.g.dart';

@HiveType(typeId: 0)
enum ScanStatus {
  @HiveField(0) idle,
  @HiveField(1) scanningBefore,
  @HiveField(2) reviewBefore,
  @HiveField(3) scanningAfter,
  @HiveField(4) reviewAfter,
  @HiveField(5) completed
}

@HiveType(typeId: 2)
enum UploadStatus {
  @HiveField(0) pending,
  @HiveField(1) compressing,
  @HiveField(2) uploading,
  @HiveField(3) completed,
  @HiveField(4) failed
}

@freezed
class ScanSession with _$ScanSession {
  @HiveType(typeId: 1)
  const factory ScanSession({
    @HiveField(0) required String id,
    @HiveField(1) required DateTime createdAt,
    @HiveField(2) @Default([]) List<String> beforePhotos,
    @HiveField(3) @Default([]) List<String> afterPhotos,
    @HiveField(4) @Default(ScanStatus.idle) ScanStatus status,
    @HiveField(5) double? latitude,
    @HiveField(6) double? longitude,
    @HiveField(7) @Default(UploadStatus.pending) UploadStatus uploadStatus,
    @HiveField(8) @Default(0.0) double uploadProgress,
  }) = _ScanSession;

  factory ScanSession.fromJson(Map<String, dynamic> json) => _$ScanSessionFromJson(json);
}
