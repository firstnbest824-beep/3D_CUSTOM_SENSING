import 'dart:math';

import 'package:flutter/foundation.dart';

import '../scan/scan_data.dart';
import 'math_vec3.dart';

class DirtyRimProjector {
  const DirtyRimProjector();

  DirtyPrepResult project({
    required List<Vec3> dirtyPointsWorld,
    required Plane rimPlane,
    required double sizeX,
    required double sizeY,
    required double dFull,
    double margin = 0.03,
    double minDepth = 0.0,
    double maxDepthMultiplier = 1.2,
  }) {
    final total = dirtyPointsWorld.length;
    if (total == 0) {
      return const DirtyPrepResult(
        projected: <DirtyProjectedPoint>[],
        totalInputPoints: 0,
        usablePoints: 0,
        usableRatio: 0,
      );
    }

    Vec3 n = rimPlane.n.normalized();
    if (n.length == 0) {
      throw StateError('Invalid rimPlane normal.');
    }
    double planeD = rimPlane.d;
    final maxDepth = dFull * maxDepthMultiplier;
    final forwardCount = _countDepthUsable(
      points: dirtyPointsWorld,
      n: n,
      planeD: planeD,
      minDepth: minDepth,
      maxDepth: maxDepth,
    );
    final flippedCount = _countDepthUsable(
      points: dirtyPointsWorld,
      n: n * -1,
      planeD: -planeD,
      minDepth: minDepth,
      maxDepth: maxDepth,
    );
    if (flippedCount > forwardCount) {
      n = n * -1;
      planeD = -planeD;
    }

    final ref = n.z.abs() < 0.9 ? const Vec3(0, 0, 1) : const Vec3(1, 0, 0);
    Vec3 u = n.cross(ref).normalized();
    if (u.length == 0) {
      u = n.cross(const Vec3(0, 1, 0)).normalized();
    }
    final v = n.cross(u).normalized();

    Vec3 centroid = const Vec3(0, 0, 0);
    for (final p in dirtyPointsWorld) {
      centroid = centroid + p;
    }
    centroid = centroid / total.toDouble();
    final origin = centroid - n * rimPlane.signedDistance(centroid);

    final halfX = sizeX / 2 + margin;
    final halfY = sizeY / 2 + margin;

    final projected = <DirtyProjectedPoint>[];
    double minDepthOut = double.infinity;
    double maxDepthOut = -double.infinity;
    double sumDepthOut = 0;
    double minA = double.infinity;
    double maxA = -double.infinity;
    double minB = double.infinity;
    double maxB = -double.infinity;

    for (final p in dirtyPointsWorld) {
      final depthFromRim = -(n.dot(p) + planeD);
      if (depthFromRim < minDepth || depthFromRim > maxDepth) {
        continue;
      }
      final d = p - origin;
      final a = d.dot(u);
      final b = d.dot(v);
      if (a < -halfX || a > halfX || b < -halfY || b > halfY) {
        continue;
      }

      projected.add(DirtyProjectedPoint(a, b, depthFromRim));
      minDepthOut = min(minDepthOut, depthFromRim);
      maxDepthOut = max(maxDepthOut, depthFromRim);
      sumDepthOut += depthFromRim;
      minA = min(minA, a);
      maxA = max(maxA, a);
      minB = min(minB, b);
      maxB = max(maxB, b);
    }

    final usable = projected.length;
    final usableRatio = total == 0 ? 0.0 : usable / total;

    if (kDebugMode) {
      if (usable == 0) {
        debugPrint(
          '[D-PREP] total=$total usable=0 usableRatio=${usableRatio.toStringAsFixed(4)}',
        );
      } else {
        final meanDepth = sumDepthOut / usable;
        debugPrint(
          '[D-PREP] total=$total usable=$usable usableRatio=${usableRatio.toStringAsFixed(4)} '
          'depth(min=${minDepthOut.toStringAsFixed(4)}, mean=${meanDepth.toStringAsFixed(4)}, max=${maxDepthOut.toStringAsFixed(4)}) '
          'aRange=(${minA.toStringAsFixed(4)},${maxA.toStringAsFixed(4)}) '
          'bRange=(${minB.toStringAsFixed(4)},${maxB.toStringAsFixed(4)})',
        );
      }
    }

    return DirtyPrepResult(
      projected: projected,
      totalInputPoints: total,
      usablePoints: usable,
      usableRatio: usableRatio,
    );
  }

  int _countDepthUsable({
    required List<Vec3> points,
    required Vec3 n,
    required double planeD,
    required double minDepth,
    required double maxDepth,
  }) {
    int count = 0;
    for (final p in points) {
      final d = -(n.dot(p) + planeD);
      if (d >= minDepth && d <= maxDepth) {
        count += 1;
      }
    }
    return count;
  }
}
