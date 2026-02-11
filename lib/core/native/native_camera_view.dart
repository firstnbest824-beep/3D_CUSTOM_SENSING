import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:scanner_app/core/native/camera_controller.dart';

class NativeCameraView extends StatelessWidget {
  final void Function(NativeCameraController) onCreated;

  const NativeCameraView({Key? key, required this.onCreated}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Android-only for v1
    if (defaultTargetPlatform != TargetPlatform.android) {
      return const Center(child: Text('Android only'));
    }

    return AndroidView(
      viewType: 'native-camera-view',
      onPlatformViewCreated: _onPlatformViewCreated,
      creationParams: const <String, dynamic>{},
      creationParamsCodec: const StandardMessageCodec(),
    );
  }

  void _onPlatformViewCreated(int id) {
    final controller = NativeCameraController();
    controller.setChannel(id);
    onCreated(controller);
  }
}
