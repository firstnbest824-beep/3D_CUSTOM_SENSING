import 'package:meta/meta.dart';

class FrameQueue {
  final List<Frame> _queue = [];
  final int _maxSize;

  FrameQueue(this._maxSize) {
    if (_maxSize <= 0) {
      throw ArgumentError('Max size must be greater than zero');
    }
  }

  bool get isEmpty => _queue.isEmpty;
  bool get isFull => _queue.length >= _maxSize;

  void addFrame(Frame frame) {
    if (isFull) {
      _queue.removeAt(0);
    }
    _queue.add(frame);
  }

  Frame? getFrame() {
    if (isEmpty) return null;
    final frame = _queue.first;
    _queue.removeAt(0);
    return frame;
  }

  void clear() {
    _queue.clear();
  }

  @override
  String toString() => '_FrameQueue($_queue)';
}