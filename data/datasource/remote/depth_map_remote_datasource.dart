import 'package:dio/dio.dart';
import 'package:domain/model/depth_map_model.dart';

class DepthMapRemoteDataSource {
  final Dio _dio;

  DepthMapRemoteDataSource(this._dio);

  Future<DepthMap> processDepthMap(DepthMap depthMap) async {
    final response = await _dio.post('/process-depth-map', data: {
      'depthValues': depthMap.depthValues,
      'width': depthMap.width,
      'height': depthMap.height,
    });

    return DepthMap(
      depthValues: List<double>.from(response.data['depthValues']),
      width: response.data['width'],
      height: response.data['height'],
    );
  }
}