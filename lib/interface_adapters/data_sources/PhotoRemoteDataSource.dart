import 'package:your_app/entities/PhotoEntity.dart';
import 'package:your_app/frameworks_drivers/DioHelper.dart';

class PhotoRemoteDataSource {
  final DioHelper _dio;

  PhotoRemoteDataSource(this._dio);

  Future<PhotoEntity> getPhoto() async {
    try {
      final response = await _dio.get('/photo');
      return PhotoEntity.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to get remote photo: $e');
    }
  }
}