import 'package:your_app/entities/PhotoEntity.dart';
import 'package:your_app/interface_adapters/data_sources/PhotoLocalDataSource.dart';
import 'package:your_app/interface_adapters/data_sources/PhotoRemoteDataSource.dart';

class PhotoRepositoryImpl implements PhotoRepository {
  final PhotoLocalDataSource _localDataSource;
  final PhotoRemoteDataSource _remoteDataSource;

  PhotoRepositoryImpl(this._localDataSource, this._remoteDataSource);

  @override
  Future<PhotoEntity> fetchPhoto() async {
    try {
      final cachedPhoto = await _localDataSource.getPhoto();
      if (cachedPhoto != null) {
        return cachedPhoto;
      }
      final remotePhoto = await _remoteDataSource.getPhoto();
      await _localDataSource.savePhoto(remotePhoto);
      return remotePhoto;
    } catch (e) {
      throw Exception('Failed to fetch photo: $e');
    }
  }
}