import 'package:test/test.dart';
import 'package:your_app/use_cases/CapturePhotoUseCase.dart';
import 'package:your_app/repositories/PhotoRepository.dart';

void main() {
  late CapturePhotoUseCase _useCase;
  late PhotoRepository _repository;

  setUp(() {
    _repository = PhotoRepositoryImpl(
      PhotoLocalDataSource(),
      PhotoRemoteDataSource(DioHelper(Dio())),
    );
    _useCase = CapturePhotoUseCase(_repository);
  });

  test('should capture photo', () async {
    // Arrange
    final mockPhoto = PhotoEntity(
      width: 1920,
      height: 1080,
      quality: 85,
      data: Uint8List(0),
    );

    // Act
    final result = await _useCase.capturePhoto();

    // Assert
    expect(result, mockPhoto);
  });
}