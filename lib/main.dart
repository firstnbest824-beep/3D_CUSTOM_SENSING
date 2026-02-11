void main() {
  // Initialize necessary services and providers
  final dio = Dio();
  final remoteDataSource = ThroughputRemoteDataSource(dio);
  final localDataSource = ThroughputLocalDataSource();
  final repository = ThroughputRepositoryImpl(remoteDataSource, localDataSource);
  final useCase = MeasureThroughputUseCase(repository);
  final provider = ThroughputProvider(useCase);

  // Add provider to the app
}