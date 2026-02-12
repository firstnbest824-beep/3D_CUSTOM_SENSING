import 'package:your_app/features/camera/data/datasources/camera_datasource.dart';
import 'package:your_app/features/camera/data/datasources/network_datasource.dart';
import 'package:your_app/core/error_handling/error_handler.dart';

class CameraRepository {
  final CameraDataSource _cameraDataSource;
  final NetworkDataSource _networkDataSource;

  CameraRepository(this._cameraDataSource, this._networkDataSource);

  Future<void> uploadImage() async {
    try {
      final byteStream = await _cameraDataSource.captureHighResolutionImage();
      await _networkDataSource.uploadImageStream(byteStream);
    } on CameraException catch (e) {
      ErrorHandler.handleCameraError(e);
    } on DioError catch (e) {
      ErrorHandler.handleNetworkError(e);
    }
  }
}