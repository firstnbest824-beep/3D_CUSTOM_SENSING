import 'package:your_app/frame_queue.dart';
import 'package:your_app/frame_processor.dart';

class ScannerViewModel with ChangeNotifier {
  final FrameQueue _frameQueue;
  final FrameProcessor _frameProcessor;
  bool _isProcessing = false;

  ScannerViewModel(this._frameQueue, this._frameProcessor) {
    _frameQueue.addListener(() {
      if (!_isProcessing && _frameQueue.isNotEmpty) {
        _startProcessing();
      }
    });
  }

  void _startProcessing() async {
    _isProcessing = true;
    notifyListeners();
    try {
      await _frameProcessor.processFrames();
    } catch (e) {
      // Handle error
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }
}