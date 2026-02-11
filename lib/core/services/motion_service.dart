import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

final motionServiceProvider = Provider<MotionService>((ref) {
  return MotionService();
});

class MotionService {
  final _streamController = StreamController<bool>.broadcast();
  StreamSubscription<UserAccelerometerEvent>? _subscription;
  
  // Configuration
  static const double _motionThreshold = 0.5; // m/s^2
  static const int _windowSize = 5; // Number of samples to smooth over (approx 100ms at 50Hz)
  
  final List<double> _magnitudeHistory = [];
  bool _isMoving = false;

  Stream<bool> get isMovingStream => _streamController.stream;
  bool get isMoving => _isMoving;

  void startListening() {
    _subscription?.cancel();
    _subscription = userAccelerometerEvents.listen((event) {
      // Calculate magnitude of acceleration (excluding gravity/bias by using userAccelerometer)
      double magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      
      _addSample(magnitude);
      _evaluateMotion();
    });
  }

  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
    _magnitudeHistory.clear();
    _isMoving = false;
    // Optional: emit false when stopping?
  }

  void _addSample(double magnitude) {
    _magnitudeHistory.add(magnitude);
    if (_magnitudeHistory.length > _windowSize) {
      _magnitudeHistory.removeAt(0);
    }
  }

  void _evaluateMotion() {
    if (_magnitudeHistory.isEmpty) return;

    // Average magnitude over the window
    double average = _magnitudeHistory.reduce((a, b) => a + b) / _magnitudeHistory.length;

    bool currentlyMoving = average > _motionThreshold;

    if (_isMoving != currentlyMoving) {
      _isMoving = currentlyMoving;
      _streamController.add(_isMoving);
    }
  }

  void dispose() {
    stopListening();
    _streamController.close();
  }
}
