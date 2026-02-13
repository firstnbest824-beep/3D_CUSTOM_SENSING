import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_app/geometry/dirty_rim_projector.dart';
import 'package:scanner_app/geometry/math_vec3.dart';
import 'package:scanner_app/scan/scan_data.dart';

void main() {
  const projector = DirtyRimProjector();
  const rimPlane = Plane(n: Vec3(0, 0, 1), d: 0);

  test('case1 normal trash surface gives usable ratio and mean depth in range', () {
    final random = Random(1);
    final points = <Vec3>[];
    for (int i = 0; i < 2000; i++) {
      points.add(
        Vec3(
          -0.28 + random.nextDouble() * 0.56,
          -0.10 + random.nextDouble() * 0.20,
          -(0.05 + random.nextDouble() * 0.07),
        ),
      );
    }

    final result = projector.project(
      dirtyPointsWorld: points,
      rimPlane: rimPlane,
      sizeX: 0.6,
      sizeY: 0.25,
      dFull: 0.18,
    );
    final meanDepth = result.projected.fold<double>(0, (s, p) => s + p.d) /
        max(1, result.projected.length);
    print(
      '[P1] usable=${result.usablePoints}/${result.totalInputPoints} '
      'ratio=${result.usableRatio.toStringAsFixed(4)} meanDepth=${meanDepth.toStringAsFixed(4)}',
    );
    expect(result.usableRatio, greaterThanOrEqualTo(0.2));
    expect(meanDepth, inInclusiveRange(0.05, 0.12));
  });

  test('case2 deep outliers are cut by maxDepthMultiplier', () {
    final random = Random(2);
    final points = <Vec3>[];
    for (int i = 0; i < 1800; i++) {
      points.add(
        Vec3(
          -0.28 + random.nextDouble() * 0.56,
          -0.10 + random.nextDouble() * 0.20,
          -(0.06 + random.nextDouble() * 0.06),
        ),
      );
    }
    for (int i = 0; i < 500; i++) {
      points.add(
        Vec3(
          -0.30 + random.nextDouble() * 0.60,
          -0.12 + random.nextDouble() * 0.24,
          -2.0,
        ),
      );
    }

    final result = projector.project(
      dirtyPointsWorld: points,
      rimPlane: rimPlane,
      sizeX: 0.6,
      sizeY: 0.25,
      dFull: 0.18,
    );
    final maxDepth = result.projected.isEmpty
        ? 0.0
        : result.projected.map((e) => e.d).reduce(max);
    print(
      '[P2] usable=${result.usablePoints}/${result.totalInputPoints} '
      'ratio=${result.usableRatio.toStringAsFixed(4)} maxDepth=${maxDepth.toStringAsFixed(4)}',
    );
    expect(maxDepth, lessThanOrEqualTo(0.18 * 1.2));
  });

  test('case3 points far above rim are removed', () {
    final random = Random(3);
    final points = <Vec3>[];
    for (int i = 0; i < 1200; i++) {
      points.add(
        Vec3(
          -0.26 + random.nextDouble() * 0.52,
          -0.09 + random.nextDouble() * 0.18,
          0.30 + random.nextDouble() * 0.20,
        ),
      );
    }

    final result = projector.project(
      dirtyPointsWorld: points,
      rimPlane: rimPlane,
      sizeX: 0.6,
      sizeY: 0.25,
      dFull: 0.18,
    );
    print(
      '[P3] usable=${result.usablePoints}/${result.totalInputPoints} '
      'ratio=${result.usableRatio.toStringAsFixed(4)}',
    );
    expect(result.usablePoints, 0);
    expect(result.usableRatio, 0);
  });

  test('case4 biased corner distribution should not collapse to zero usable', () {
    final random = Random(44);
    final points = <Vec3>[];
    for (int i = 0; i < 1500; i++) {
      points.add(
        Vec3(
          0.18 + random.nextDouble() * 0.10,
          0.06 + random.nextDouble() * 0.08,
          -(0.05 + random.nextDouble() * 0.06),
        ),
      );
    }
    final result = projector.project(
      dirtyPointsWorld: points,
      rimPlane: rimPlane,
      sizeX: 0.6,
      sizeY: 0.25,
      dFull: 0.18,
    );
    final s = _stats(result);
    print('[P4] $s');
    expect(result.usablePoints, greaterThan(0));
    expect(result.usableRatio, greaterThanOrEqualTo(0.05));
  });

  test('case5 tilted rim plane keeps positive depth and usable points', () {
    final n = Vec3(0.1, 0.0, 0.995).normalized();
    final tiltedRim = Plane(n: n, d: 0);
    final points = _generateBelowPlanePoints(
      plane: tiltedRim,
      count: 1800,
      sizeU: 0.55,
      sizeV: 0.22,
      depthMin: 0.04,
      depthMax: 0.12,
      seed: 55,
    );
    final result = projector.project(
      dirtyPointsWorld: points,
      rimPlane: tiltedRim,
      sizeX: 0.6,
      sizeY: 0.25,
      dFull: 0.18,
    );
    final s = _stats(result);
    print('[P5] $s');
    expect(result.usablePoints, greaterThan(0));
    expect(result.usableRatio, greaterThan(0));
    expect(s.minDepth, greaterThanOrEqualTo(0));
  });

  test('case6 ref singular normals n=(1,0,0) and n=(0,1,0) should still project', () {
    final planeX = Plane(n: const Vec3(1, 0, 0), d: 0);
    final pointsX = _generateBelowPlanePoints(
      plane: planeX,
      count: 1200,
      sizeU: 0.50,
      sizeV: 0.20,
      depthMin: 0.03,
      depthMax: 0.10,
      seed: 61,
    );
    final resultX = projector.project(
      dirtyPointsWorld: pointsX,
      rimPlane: planeX,
      sizeX: 0.6,
      sizeY: 0.25,
      dFull: 0.18,
    );
    print('[P6-X] ${_stats(resultX)}');
    expect(resultX.usablePoints, greaterThan(0));

    final planeY = Plane(n: const Vec3(0, 1, 0), d: 0);
    final pointsY = _generateBelowPlanePoints(
      plane: planeY,
      count: 1200,
      sizeU: 0.50,
      sizeV: 0.20,
      depthMin: 0.03,
      depthMax: 0.10,
      seed: 62,
    );
    final resultY = projector.project(
      dirtyPointsWorld: pointsY,
      rimPlane: planeY,
      sizeX: 0.6,
      sizeY: 0.25,
      dFull: 0.18,
    );
    print('[P6-Y] ${_stats(resultY)}');
    expect(resultY.usablePoints, greaterThan(0));
  });

  test('case7 dFull boundary noise keeps normal points and clips outliers', () {
    final random = Random(77);
    final points = <Vec3>[];
    for (int i = 0; i < 1500; i++) {
      points.add(
        Vec3(
          -0.26 + random.nextDouble() * 0.52,
          -0.09 + random.nextDouble() * 0.18,
          -(0.07 + random.nextDouble() * 0.08),
        ),
      );
    }
    for (int i = 0; i < 400; i++) {
      final d = 0.18 * 1.2 - 0.005 + random.nextDouble() * 0.012;
      points.add(
        Vec3(
          -0.26 + random.nextDouble() * 0.52,
          -0.09 + random.nextDouble() * 0.18,
          -d,
        ),
      );
    }
    final result = projector.project(
      dirtyPointsWorld: points,
      rimPlane: rimPlane,
      sizeX: 0.6,
      sizeY: 0.25,
      dFull: 0.18,
    );
    final s = _stats(result);
    print('[P7] $s');
    expect(s.maxDepth, lessThanOrEqualTo(0.18 * 1.2));
    expect(result.usableRatio, greaterThanOrEqualTo(0.2));
  });
}

_ProjStats _stats(DirtyPrepResult result) {
  if (result.projected.isEmpty) {
    return const _ProjStats(
      total: 0,
      usable: 0,
      ratio: 0,
      minDepth: 0,
      meanDepth: 0,
      maxDepth: 0,
      minA: 0,
      maxA: 0,
      minB: 0,
      maxB: 0,
    );
  }
  double minDepth = double.infinity;
  double maxDepth = -double.infinity;
  double sumDepth = 0;
  double minA = double.infinity;
  double maxA = -double.infinity;
  double minB = double.infinity;
  double maxB = -double.infinity;
  for (final p in result.projected) {
    minDepth = min(minDepth, p.d);
    maxDepth = max(maxDepth, p.d);
    sumDepth += p.d;
    minA = min(minA, p.a);
    maxA = max(maxA, p.a);
    minB = min(minB, p.b);
    maxB = max(maxB, p.b);
  }
  return _ProjStats(
    total: result.totalInputPoints,
    usable: result.usablePoints,
    ratio: result.usableRatio,
    minDepth: minDepth,
    meanDepth: sumDepth / result.projected.length,
    maxDepth: maxDepth,
    minA: minA,
    maxA: maxA,
    minB: minB,
    maxB: maxB,
  );
}

List<Vec3> _generateBelowPlanePoints({
  required Plane plane,
  required int count,
  required double sizeU,
  required double sizeV,
  required double depthMin,
  required double depthMax,
  required int seed,
}) {
  final random = Random(seed);
  final n = plane.n.normalized();
  final ref = n.z.abs() < 0.9 ? const Vec3(0, 0, 1) : const Vec3(1, 0, 0);
  Vec3 u = n.cross(ref).normalized();
  if (u.length == 0) {
    u = n.cross(const Vec3(0, 1, 0)).normalized();
  }
  final v = n.cross(u).normalized();
  Vec3 origin = const Vec3(0, 0, 0);
  if (n.length > 0) {
    origin = n * (-plane.d / n.dot(n));
  }
  final points = <Vec3>[];
  for (int i = 0; i < count; i++) {
    final a = (random.nextDouble() - 0.5) * sizeU;
    final b = (random.nextDouble() - 0.5) * sizeV;
    final depth = depthMin + random.nextDouble() * (depthMax - depthMin);
    points.add(origin + u * a + v * b - n * depth);
  }
  return points;
}

class _ProjStats {
  const _ProjStats({
    required this.total,
    required this.usable,
    required this.ratio,
    required this.minDepth,
    required this.meanDepth,
    required this.maxDepth,
    required this.minA,
    required this.maxA,
    required this.minB,
    required this.maxB,
  });

  final int total;
  final int usable;
  final double ratio;
  final double minDepth;
  final double meanDepth;
  final double maxDepth;
  final double minA;
  final double maxA;
  final double minB;
  final double maxB;

  @override
  String toString() {
    return 'total=$total usable=$usable ratio=${ratio.toStringAsFixed(4)} '
        'depth(min=${minDepth.toStringAsFixed(4)},mean=${meanDepth.toStringAsFixed(4)},max=${maxDepth.toStringAsFixed(4)}) '
        'aRange=(${minA.toStringAsFixed(4)},${maxA.toStringAsFixed(4)}) '
        'bRange=(${minB.toStringAsFixed(4)},${maxB.toStringAsFixed(4)})';
  }
}
