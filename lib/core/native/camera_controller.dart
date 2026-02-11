import 'package:flutter/services.dart';

class NativeCameraController {
  late MethodChannel _channel;

  void setChannel(int viewId) {
    _channel = MethodChannel('native_camera_view_$viewId');
  }

  Future<void> lockExposure() async {
    await _channel.invokeMethod('lockExposure');
  }

  Future<void> unlockExposure() async {
    await _channel.invokeMethod('unlockExposure');
  }

  Future<String?> takePicture() async {
    return await _channel.invokeMethod<String>('takePicture');
  }

  Future<void> lockFocus() async {
    await _channel.invokeMethod('lockFocus');
  }

  Future<void> unlockFocus() async {
    await _channel.invokeMethod('unlockFocus');
  }
}
