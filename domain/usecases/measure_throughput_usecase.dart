class MeasureThroughputUseCase {
  final ThroughputRepository _repository;

  MeasureThroughputUseCase(this._repository);

  Stream<double> measureThroughput(String networkCondition) async* {
    // Implement logic to measure frames/sec
    // and yield the result
  }
}