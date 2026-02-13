import 'dart:math';

import '../scan/scan_data.dart';
import 'math_vec3.dart';

class RansacPlaneResult {
  const RansacPlaneResult({
    required this.plane,
    required this.inliers,
  });

  final Plane plane;
  final List<Vec3> inliers;
}

class PlaneRansac {
  const PlaneRansac({
    this.iterations = 160,
    this.inlierThreshold = 0.015,
    this.minInliers = 120,
  });

  final int iterations;
  final double inlierThreshold;
  final int minInliers;

  RansacPlaneResult? fitLargestPlane(List<Vec3> points) {
    if (points.length < 3) {
      return null;
    }

    final random = Random(73);
    Plane? bestPlane;
    List<Vec3> bestInliers = <Vec3>[];

    for (int i = 0; i < iterations; i++) {
      final a = points[random.nextInt(points.length)];
      final b = points[random.nextInt(points.length)];
      final c = points[random.nextInt(points.length)];

      final n = (b - a).cross(c - a).normalized();
      if (n.length == 0) {
        continue;
      }

      final d = -n.dot(a);
      final plane = Plane(n: n, d: d);

      final inliers = <Vec3>[];
      for (final p in points) {
        final dist = plane.signedDistance(p).abs();
        if (dist < inlierThreshold) {
          inliers.add(p);
        }
      }

      if (inliers.length > bestInliers.length) {
        bestInliers = inliers;
        bestPlane = plane;
      }
    }

    if (bestPlane == null || bestInliers.length < minInliers) {
      return null;
    }

    return RansacPlaneResult(plane: bestPlane, inliers: bestInliers);
  }
}
