import 'package:domain/model/depth_map_model.dart';

abstract class DepthMapRepository {
  Future<DepthMap> processDepthMap(DepthMap depthMap);
}