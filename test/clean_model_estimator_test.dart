import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_app/geometry/clean_model_estimator.dart';
import 'package:scanner_app/geometry/math_vec3.dart';

void main() {
  final estimator = const CleanModelEstimator();

  test('baseline clean model stays in realistic range', () async {
    final points = _generateBoxPoints(
      rimCount: 1800,
      bottomCount: 2400,
      wallCount: 1800,
      sizeX: 0.60,
      sizeY: 0.25,
      depth: 0.18,
      seed: 7,
    );
    final model = await estimator.estimate(points);
    print(
      '[T0] sizeX=${model.sizeX.toStringAsFixed(4)} '
      'sizeY=${model.sizeY.toStringAsFixed(4)} dFull=${model.dFull.toStringAsFixed(4)}',
    );
    expect(model.sizeX, inInclusiveRange(0.10, 1.50));
    expect(model.sizeY, inInclusiveRange(0.10, 1.50));
    expect(model.dFull, inInclusiveRange(0.03, 1.00));
  });

  test('case A: sparse rim with dense bottom either estimates or fails loudly', () async {
    final points = _generateBoxPoints(
      rimCount: 80,
      bottomCount: 4200,
      wallCount: 2600,
      sizeX: 0.60,
      sizeY: 0.25,
      depth: 0.18,
      seed: 11,
    );
    try {
      final model = await estimator.estimate(points);
      print(
        '[TA] sizeX=${model.sizeX.toStringAsFixed(4)} '
        'sizeY=${model.sizeY.toStringAsFixed(4)} dFull=${model.dFull.toStringAsFixed(4)}',
      );
      expect(model.sizeX, inInclusiveRange(0.10, 1.50));
      expect(model.sizeY, inInclusiveRange(0.10, 1.50));
      expect(model.dFull, inInclusiveRange(0.03, 1.00));
    } on StateError catch (e) {
      print('[TA] failed loudly: $e');
    }
  });

  test('case B: upper outliers should not silently corrupt rim depth', () async {
    final points = _generateBoxPoints(
      rimCount: 1200,
      bottomCount: 2200,
      wallCount: 1500,
      sizeX: 0.60,
      sizeY: 0.25,
      depth: 0.18,
      seed: 19,
    );
    final random = Random(101);
    for (int i = 0; i < 1200; i++) {
      points.add(
        Vec3(
          -0.3 + random.nextDouble() * 1.2,
          -0.3 + random.nextDouble() * 1.2,
          0.45 + random.nextDouble() * 0.20,
        ),
      );
    }

    try {
      final model = await estimator.estimate(points);
      print(
        '[TB] sizeX=${model.sizeX.toStringAsFixed(4)} '
        'sizeY=${model.sizeY.toStringAsFixed(4)} dFull=${model.dFull.toStringAsFixed(4)}',
      );
      expect(model.sizeX, inInclusiveRange(0.10, 1.50));
      expect(model.sizeY, inInclusiveRange(0.10, 1.50));
      expect(model.dFull, closeTo(0.18, 0.12));
    } on StateError catch (e) {
      print('[TB] failed loudly: $e');
    }
  });

  test('case C: tilted orientation should avoid XY explosion', () async {
    final points = _generateBoxPoints(
      rimCount: 1600,
      bottomCount: 2200,
      wallCount: 1700,
      sizeX: 0.60,
      sizeY: 0.25,
      depth: 0.18,
      seed: 29,
      yawRad: pi / 3,
      pitchRad: pi / 12,
      tx: 0.7,
      ty: -0.4,
      tz: 0.15,
    );

    final model = await estimator.estimate(points);
    print(
      '[TC] sizeX=${model.sizeX.toStringAsFixed(4)} '
      'sizeY=${model.sizeY.toStringAsFixed(4)} dFull=${model.dFull.toStringAsFixed(4)}',
    );
    expect(model.sizeX, inInclusiveRange(0.10, 1.50));
    expect(model.sizeY, inInclusiveRange(0.10, 1.50));
    expect(model.dFull, inInclusiveRange(0.03, 1.00));
    expect(model.sizeX * model.sizeY, lessThan(0.40));
  });
}

List<Vec3> _generateBoxPoints({
  required int rimCount,
  required int bottomCount,
  required int wallCount,
  required double sizeX,
  required double sizeY,
  required double depth,
  required int seed,
  double yawRad = 0,
  double pitchRad = 0,
  double tx = 0,
  double ty = 0,
  double tz = 0,
}) {
  final random = Random(seed);
  final points = <Vec3>[];

  for (int i = 0; i < rimCount; i++) {
    points.add(
      _transform(
        Vec3(
          random.nextDouble() * sizeX,
          random.nextDouble() * sizeY,
          (random.nextDouble() - 0.5) * 0.004,
        ),
        yawRad: yawRad,
        pitchRad: pitchRad,
        tx: tx,
        ty: ty,
        tz: tz,
      ),
    );
  }
  for (int i = 0; i < bottomCount; i++) {
    points.add(
      _transform(
        Vec3(
          random.nextDouble() * sizeX,
          random.nextDouble() * sizeY,
          -depth + (random.nextDouble() - 0.5) * 0.004,
        ),
        yawRad: yawRad,
        pitchRad: pitchRad,
        tx: tx,
        ty: ty,
        tz: tz,
      ),
    );
  }
  for (int i = 0; i < wallCount; i++) {
    final side = i % 4;
    final z = -depth + random.nextDouble() * depth;
    Vec3 p;
    if (side == 0) {
      p = Vec3(0, random.nextDouble() * sizeY, z);
    } else if (side == 1) {
      p = Vec3(sizeX, random.nextDouble() * sizeY, z);
    } else if (side == 2) {
      p = Vec3(random.nextDouble() * sizeX, 0, z);
    } else {
      p = Vec3(random.nextDouble() * sizeX, sizeY, z);
    }
    points.add(
      _transform(
        p,
        yawRad: yawRad,
        pitchRad: pitchRad,
        tx: tx,
        ty: ty,
        tz: tz,
      ),
    );
  }
  return points;
}

Vec3 _transform(
  Vec3 p, {
  required double yawRad,
  required double pitchRad,
  required double tx,
  required double ty,
  required double tz,
}) {
  final cy = cos(yawRad);
  final sy = sin(yawRad);
  final cp = cos(pitchRad);
  final sp = sin(pitchRad);

  final x1 = cy * p.x - sy * p.y;
  final y1 = sy * p.x + cy * p.y;
  final z1 = p.z;

  final x2 = x1;
  final y2 = cp * y1 - sp * z1;
  final z2 = sp * y1 + cp * z1;

  return Vec3(x2 + tx, y2 + ty, z2 + tz);
}
