import 'package:your_app/frame_queue.dart';

class CameraService {
  final FrameQueue _frameQueue;

  CameraService(this._frameQueue);

  void startCapturing() {
    // Assume camera is initialized
    camera.startCapture().listen((frame) {
      _frameQueue.addFrame(frame);
    });
  }
}