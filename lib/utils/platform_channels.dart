import 'package:flutter/services.dart';
import 'package:your_app/domain/models/metadata/capture_metadata.dart';

class MetadataPlatformChannel {
  static const _channel = MethodChannel('metadata_channel');

  static Future<CaptureMetadata> receiveMetadata() async {
    final metadataMap = await _channel.invokeMethod('sendMetadata');
    return CaptureMetadata.fromJson(metadataMap);
  }
}