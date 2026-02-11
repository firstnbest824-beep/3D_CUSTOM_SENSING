class ThroughputProvider with ChangeNotifier {
  double? _framesPerSecond;
  String? _networkCondition;

  double? get framesPerSecond => _framesPerSecond;
  String? get networkCondition => _networkCondition;

  final MeasureThroughputUseCase _useCase;

  ThroughputProvider(this._useCase);

  Future<void> startMeasurement(String networkCondition) async {
    // Implement measurement start logic
  }

  Future<void> stopMeasurement() async {
    // Implement measurement stop logic
  }
}