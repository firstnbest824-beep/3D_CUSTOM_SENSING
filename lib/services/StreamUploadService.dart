import 'package:dio/dio.dart';
import 'package:your_app/models/ImageStreamUploadModel.dart';
import 'package:your_app/repositories/IUploadRepository.dart';
import 'package:your_app/utils/StreamUploadUtil.dart';

class StreamUploadService implements IUploadRepository {
  final Dio _dio = DioHelper.getDioInstance();

  @override
  Future<bool> uploadImageStream(ImageStreamUploadModel model) async {
    try {
      // 이미지 데이터를 스트림으로 변환
      final imageStream = await StreamUploadUtil.imageToMultipartStream(model.imageBytes);

      final formData = FormData(
        {
          'image': MultipartFile.fromStream(
            imageStream,
            filename: 'image.jpg',
            contentType: MediaType.parse('image/jpeg'),
          ),
          'metadata': model.metadata,
        },
      );

      final response = await _dio.post(
        '/upload',
        data: formData,
        onSendProgress: (int sent, int total) {
          final progress = StreamUploadUtil.calculateProgress(sent, total);
          // ViewModel에 진행률 更新
          // 예: uploadViewModel.progress = progress
        },
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } on DioError catch (e) {
      // 오류 처리
      final errorMessage = DioErrorHelper.parseDioError(e);
      // 예: uploadViewModel.error = errorMessage
      return false;
    }
  }
}