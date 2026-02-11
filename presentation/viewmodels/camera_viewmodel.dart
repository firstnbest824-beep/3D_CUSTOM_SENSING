import 'package:your_app/data/repositories/camera_repository.dart';
import 'package:your_app/domain/models/camera_image.dart';
import 'package:your_app/domain/models/metadata/capture_metadata.dart';

class CameraViewModel with ChangeNotifier {
  final CameraRepository _repository;

  CameraViewModel(this._repository) {
    _repository.captureWithMetadata().then((result) {
      _processResult(result);
    }).catchError((error) {
      _handleError(error);
    });
  }

  void _processResult(CameraImageWithMetadata result) {
    // Process the result and notify listeners
  }

  void _handleError(dynamic error) {
    // Handle errors and notify listeners
  }
}