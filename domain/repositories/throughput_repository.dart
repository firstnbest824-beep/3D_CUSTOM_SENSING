abstract class ThroughputRepository {
  Future<void> saveThroughput(FrameThroughputEntity entity);
  Future<List<FrameThroughputEntity>> getThroughputData();
}

class ThroughputRepositoryImpl implements ThroughputRepository {
  final ThroughputRemoteDataSource _remoteDataSource;
  final ThroughputLocalDataSource _localDataSource;

  ThroughputRepositoryImpl(this._remoteDataSource, this._localDataSource);

  @override
  Future<void> saveThroughput(FrameThroughputEntity entity) async {
    // Implement logic to save throughput data
  }

  @override
  Future<List<FrameThroughputEntity>> getThroughputData() async {
    // Implement logic to get throughput data
  }
}