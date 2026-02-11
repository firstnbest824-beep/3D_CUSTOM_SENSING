import 'package:dio/dio.dart';
import 'package:your_app/network_service.dart';

class FrameProcessor {
  final NetworkService _networkService;
  final FrameQueue _frameQueue;

  FrameProcessor(this._networkService, this._frameQueue);

  Future<void> processFrames() async {
    while (true) {
      final frame = _frameQueue.getFrame();
      if (frame == null) continue;

      try {
        final response = await _networkService.sendFrame(frame);
        // Handle server response
      } on DioError catch (e) {
        // Handle network error
        if (e.type != DioErrorType.cancel) {
          // Retry logic if needed
        }
      }
    }
  }
}