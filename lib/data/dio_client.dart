import 'package:dio/dio.dart';
import 'package:your_app/data/models/estimate_request.dart';
import 'package:your_app/data/models/estimate_response.dart';

class DioClient {
  final Dio _dio;

  DioClient(this._dio);

  Future<EstimateResponse> postEstimate(EstimateRequest request) async {
    try {
      final response = await _dio.post(
        '/estimate',
        data: FormData(
          map: {
            'image': MultipartFile.fromBytes(
              request.imageBytes,
              filename: 'image.jpg',
              contentType: MediaType.parse('image/jpeg'),
            ),
            'metadata': request.metadata,
          },
        ),
      );

      return EstimateResponse.fromJson(response.data);
    } on DioError catch (e) {
      throw Exception('Failed to post estimate: ${e.message}');
    }
  }
}