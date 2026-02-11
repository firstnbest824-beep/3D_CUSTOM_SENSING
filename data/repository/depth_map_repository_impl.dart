import 'package:data/datasource/remote/depth_map_remote_datasource.dart';
import 'package:domain/repository/depth_map_repository.dart';

class DepthMapRepositoryImpl implements DepthMapRepository {
  final DepthMapRemoteDataSource _remoteDataSource;

  DepthMapRepositoryImpl(this._remoteDataSource);

  @override
  Future<DepthMap> processDepthMap(DepthMap depthMap) async {
    return await _remoteDataSource.processDepthMap(depthMap);
  }
}