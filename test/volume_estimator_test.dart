import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_app/volume/box_model.dart';
import 'package:scanner_app/volume/matrix4.dart';
import 'package:scanner_app/volume/vec3.dart';
import 'package:scanner_app/volume/volume_estimator.dart';

void main() {
  final BoxModel box = BoxModel(
    worldToBox: Matrix4(<double>[
      1, 0, 0, 0,
      0, 1, 0, 0,
      0, 0, 1, 0,
      0, 0, 0, 1,
    ]),
    sizeX: 0.6,
    sizeY: 0.25,
    sizeZ: 0.18,
    margin: 0.02,
  );

  test('outlier z is clamped under box max height', () async {
    final estimator = const VolumeEstimator(defaultGridDelta: 0.01, maxCells: 40000);
    final points = List<Vec3>.generate(
      2000,
      (i) => Vec3((i % 60) * 0.01, ((i ~/ 60) % 25) * 0.01, 0.5),
    );

    final result = await estimator.estimateVolumeCm3(dirtyWorldPoints: points, boxModel: box);

    const fullVolumeCm3 = 0.6 * 0.25 * 0.18 * 1000000;
    expect(result.volumeCm3 <= fullVolumeCm3, isTrue);
  });

  test('maxCells constraint increases delta to keep grid bounded', () async {
    final largeBox = BoxModel(
      worldToBox: Matrix4(<double>[
        1, 0, 0, 0,
        0, 1, 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1,
      ]),
      sizeX: 6.0,
      sizeY: 2.5,
      sizeZ: 0.18,
      margin: 0.02,
    );

    final estimator = const VolumeEstimator(defaultGridDelta: 0.01, maxCells: 40000);
    final points = List<Vec3>.generate(
      5000,
      (i) => Vec3((i % 600) * 0.01, ((i ~/ 600) % 250) * 0.01, 0.05),
    );

    final result = await estimator.estimateVolumeCm3(
      dirtyWorldPoints: points,
      boxModel: largeBox,
    );

    expect(result.heightMap.nx * result.heightMap.ny <= 40000, isTrue);
  });

  test('empty floor points produce near-zero volume', () async {
    final estimator = const VolumeEstimator(defaultGridDelta: 0.01, maxCells: 40000);
    final points = List<Vec3>.generate(
      3000,
      (i) => Vec3((i % 60) * 0.01, ((i ~/ 60) % 25) * 0.01, 0.0),
    );

    final result = await estimator.estimateVolumeCm3(dirtyWorldPoints: points, boxModel: box);

    expect(result.volumeCm3 < 1.0, isTrue);
  });
}
