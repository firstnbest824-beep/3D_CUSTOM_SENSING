import 'package:your_app/entities/PhotoEntity.dart';
import 'package:your_app/repositories/PhotoRepository.dart';

class CapturePhotoUseCase {
  final PhotoRepository _repository;

  CapturePhotoUseCase(this._repository);

  Future<PhotoEntity> capturePhoto() async {
    try {
      final photo = await _repository.fetchPhoto();
      return photo;
    } catch (e) {
      throw Exception('Failed to capture photo: $e');
    }
  }
}