import 'package:test/test.dart';
import 'package:your_app/interface_adapters/repositories/PhotoRepository.dart';
import 'package:your_app/interface_adapters/data_sources/PhotoLocalDataSource.dart';
import 'package:your_app/interface_adapters/data_sources/PhotoRemoteDataSource.dart';

void main() {
  late PhotoRepository _repository;
  late PhotoLocalDataSource _localDataSource;
  late PhotoRemoteDataSource _remoteDataSource;

  setUp(() {
    _localDataSource = PhotoLocalDataSource();
    _remoteDataSource = PhotoRemoteDataSource(DioHelper(Dio()));
    _repository = PhotoRepositoryImpl(_localDataSource, _remoteDataSource);
  });

  test('should fetch photo from repository', () async {
    // Arrange
    final mockPhoto = PhotoEntity(
      width: 1920,
      height: 1080,
      quality: 85,
      data: Uint8List(0),
    );

    // Act
    final result = await _repository.fetchPhoto();

    // Assert
    expect(result, mockPhoto);
  });
}