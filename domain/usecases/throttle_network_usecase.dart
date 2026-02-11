import 'package:async/async.dart';

abstract class ThrottleNetworkUseCase {
  Future<UploadResult> execute(File image, String token, CancellationToken cancelToken);
}

class ThrottleNetworkUseCaseImpl implements ThrottleNetworkUseCase {
  final ImageUploadDataSource _dataSource;

  ThrottleNetworkUseCaseImpl(this._dataSource);

  @override
  Future<UploadResult> execute(File image, String token, CancellationToken cancelToken) async {
    try {
      return await _dataSource.uploadImage(image, token);
    } catch (e) {
      if (e is UploadException) {
        throw e;
      }
      throw UploadException(message: '업로드 실패: $e');
    }
  }
}