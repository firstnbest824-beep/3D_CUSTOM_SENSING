import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:midas_repository/model/midas_response.dart';

class MiDaSDepthRepository implements DepthRepository {
  final Dio _dio;

  MiDaSDepthRepository(this._dio);

  @override
  Future<MiDaSResponse> estimateDepth(File image) async {
    // JPEG 압축
    final compressedImage = await compressImage(image, quality: 85);

    // Dio를 사용한 서버 요청
    final response = await _dio.post(
      'http://your_server_url/estimate_depth',
      data: FormData.fromMap({
        'image': MultipartFile.fromBytes(
          compressedImage,
          filename: 'image.jpg',
          contentType: MediaType.parse('image/jpeg'),
        ),
      }),
    );

    return MiDaSResponse.fromJson(response.data);
  }

  Future<Uint8List> compressImage(File image, {int quality = 85}) async {
    // 이미지 resizing 및 JPEG 압축
    final ui.Image uiImage = await decodeImageFromList(image.readAsBytesSync());
    final ByteData byteData = await uiImage.toByteData(format: ui.ImageFormat.jpeg, quality: quality/100);
    return byteData!.buffer.asUint8List();
  }
}