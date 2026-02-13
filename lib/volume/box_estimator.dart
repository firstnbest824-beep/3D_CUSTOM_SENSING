import 'box_model.dart';
import 'matrix4.dart';
import 'vec3.dart';

abstract class BoxEstimator {
  Future<BoxModel> estimate(List<Vec3> cleanWorldPoints);
}

class MockBoxEstimator implements BoxEstimator {
  const MockBoxEstimator();

  @override
  Future<BoxModel> estimate(List<Vec3> cleanWorldPoints) async {
    return BoxModel(
      worldToBox: Matrix4(<double>[
        1, 0, 0, 0,
        0, 1, 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1,
      ]),
      sizeX: 0.60,
      sizeY: 0.25,
      sizeZ: 0.18,
      margin: 0.02,
    );
  }
}

class RansacBoxEstimator implements BoxEstimator {
  const RansacBoxEstimator();

  @override
  Future<BoxModel> estimate(List<Vec3> cleanWorldPoints) {
    throw UnimplementedError('RansacBoxEstimator is reserved for native integration.');
  }
}
