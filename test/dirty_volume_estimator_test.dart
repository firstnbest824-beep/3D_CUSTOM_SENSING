import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_app/geometry/dirty_volume_estimator.dart';
import 'package:scanner_app/scan/scan_data.dart';

void main() {
  const estimator = DirtyVolumeEstimator();

  test('case1 uniform minD -> expected volume', () {
    const nx = 60;
    const ny = 25;
    const delta = 0.01;
    final minD = List<double>.filled(nx * ny, 0.10);
    final grid = HeightGrid(
      delta: delta,
      nx: nx,
      ny: ny,
      minD: minD,
      filledCells: nx * ny,
      coverage: 1.0,
      minMinD: 0.10,
      meanMinD: 0.10,
      maxMinD: 0.10,
    );
    final v = estimator.estimateVolumeCm3(grid: grid, dFull: 0.18);
    expect(v, closeTo(12000.0, 200.0));
  });

  test('case2 half filled -> expected half volume', () {
    const nx = 60;
    const ny = 25;
    const delta = 0.01;
    final minD = List<double>.filled(nx * ny, double.infinity);
    for (int i = 0; i < (nx * ny) ~/ 2; i++) {
      minD[i] = 0.10;
    }
    final grid = HeightGrid(
      delta: delta,
      nx: nx,
      ny: ny,
      minD: minD,
      filledCells: (nx * ny) ~/ 2,
      coverage: 0.5,
      minMinD: 0.10,
      meanMinD: 0.10,
      maxMinD: 0.10,
    );
    final v = estimator.estimateVolumeCm3(grid: grid, dFull: 0.18);
    expect(v, closeTo(6000.0, 200.0));
  });

  test('case3 clamp and cap behavior', () {
    const nx = 2;
    const ny = 1;
    const delta = 0.01;
    final minD = <double>[-1.0, 10.0];
    final grid = HeightGrid(
      delta: delta,
      nx: nx,
      ny: ny,
      minD: minD,
      filledCells: 2,
      coverage: 1.0,
      minMinD: -1.0,
      meanMinD: 4.5,
      maxMinD: 10.0,
    );
    final v = estimator.estimateVolumeCm3(grid: grid, dFull: 0.18);
    final fullCm3 = (nx * delta) * (ny * delta) * 0.18 * 1000000.0;
    expect(v, greaterThanOrEqualTo(0.0));
    expect(v, lessThanOrEqualTo(fullCm3));
  });

  test('case4 empty grid returns zero', () {
    const nx = 60;
    const ny = 25;
    final minD = List<double>.filled(nx * ny, double.infinity);
    final grid = HeightGrid(
      delta: 0.01,
      nx: nx,
      ny: ny,
      minD: minD,
      filledCells: 0,
      coverage: 0.0,
      minMinD: null,
      meanMinD: null,
      maxMinD: null,
    );
    final v = estimator.estimateVolumeCm3(grid: grid, dFull: 0.18);
    expect(v, 0.0);
  });
}
