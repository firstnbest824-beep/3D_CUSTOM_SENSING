import 'package:flutter/material.dart';
import 'package:your_app/core/error_handling/error_handler.dart';
import 'package:your_app/features/camera/data/repositories/camera_repository.dart';

class CameraViewModel with ChangeNotifier {
  final CameraRepository _repository;
  bool _isLoading = false;

  CameraViewModel(this._repository);

  Future<void> captureAndUploadImage() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _repository.uploadImage();
      _showSnackBar('Image uploaded successfully');
    } on Exception catch (e) {
      ErrorHandler.handleCameraError(e);
      _showSnackBar('Failed to upload image');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _showSnackBar(String message) {
    // Implement your snack bar here
    print('SNACK BAR: $message');
  }

  bool get isLoading => _isLoading;
}