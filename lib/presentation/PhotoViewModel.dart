import 'package:your_app/use_cases/CapturePhotoUseCase.dart';
import 'package:your_app/entities/PhotoEntity.dart';

class PhotoViewModel with ChangeNotifier {
  final CapturePhotoUseCase _useCase;
  PhotoEntity? _capturedPhoto;
  bool _isLoading = false;

  PhotoViewModel(this._useCase);

  PhotoEntity? get capturedPhoto => _capturedPhoto;

  bool get isLoading => _isLoading;

  Future<void> capturePhoto() async {
    _isLoading = true;
    notifyListeners();
    try {
      final photo = await _useCase.capturePhoto();
      _capturedPhoto = photo;
      notifyListeners();
    } catch (e) {
      // Handle error
      notifyListeners();
    } finally {
      _isLoading = false;
    }
  }
}