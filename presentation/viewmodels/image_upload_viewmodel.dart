import 'package:rxdart/rxdart.dart';
import 'package:async/async.dart';

class ImageUploadViewModel extends ViewModel {
  final ThrottleNetworkUseCase _useCase;

  ImageUploadViewModel(this._useCase);

  final _uploadProgress = BehaviorSubject<double>.seeded(0.0);
  final _uploadResult = PublishSubject<UploadResult>();
  final _cancelToken = CancellationToken();

  void uploadImage(File image, String token) {
    _useCase.execute(image, token, _cancelToken).asStream().listen(
      (result) {
        _uploadResult.add(result);
      },
      onError: (error) {
        if (error is UploadException) {
          _uploadResult.addError(error);
        } else {
          _uploadResult.addError(
            UploadException(message: '업로드 실패: $error'),
          );
        }
      },
    );
  }

  void cancelUpload() {
    _cancelToken.cancel();
    _uploadResult.addError(
      UploadException(message: '업로드가 취소되었습니다.'),
    );
  }

  Stream<double> get progress => _uploadProgress.stream;

  Stream<UploadResult> get result => _uploadResult.stream;
}