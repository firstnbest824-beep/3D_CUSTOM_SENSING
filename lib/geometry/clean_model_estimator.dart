import 'dart:math';

import '../scan/scan_data.dart';
import 'math_vec3.dart';
import 'plane_ransac.dart';

class CleanModelEstimator {
  const CleanModelEstimator({
    this.quantileRatio = 0.1,
    this.planeInlierDistance = 0.015,
    this.minGlobalInlierRatio = 0.07,
    this.minPlaneParallelDot = 0.9,
  });

  final double quantileRatio;
  final double planeInlierDistance;
  final double minGlobalInlierRatio;
  final double minPlaneParallelDot;

  Future<CleanModel> estimate(List<Vec3> pointsWorld) async {
    if (pointsWorld.length < 50) {
      throw StateError('Not enough points for CLEAN model estimation.');
    }

    final sortedByZ = List<Vec3>.from(pointsWorld)
      ..sort((a, b) => a.z.compareTo(b.z));
    final int sliceCount = max(30, (sortedByZ.length * quantileRatio).round());
    final topCandidates = sortedByZ.sublist(sortedByZ.length - sliceCount);
    final bottomCandidates = sortedByZ.sublist(0, sliceCount);

    final ransac = const PlaneRansac(minInliers: 24, iterations: 180, inlierThreshold: 0.01);
    final rimFit = ransac.fitLargestPlane(topCandidates);
    final bottomFit = ransac.fitLargestPlane(bottomCandidates);
    if (rimFit == null || bottomFit == null) {
      throw StateError('Failed to fit rim/bottom plane from CLEAN points.');
    }

    final rimPlane = _normalizePlane(rimFit.plane);
    Plane bottomPlane = _normalizePlane(bottomFit.plane);
    if (rimPlane.n.dot(bottomPlane.n) < 0) {
      bottomPlane = Plane(n: bottomPlane.n * -1, d: -bottomPlane.d);
    }

    final rimRatio = _inlierRatio(pointsWorld, rimPlane, planeInlierDistance);
    final bottomRatio = _inlierRatio(pointsWorld, bottomPlane, planeInlierDistance);
    if (rimRatio < minGlobalInlierRatio) {
      throw StateError('Rim plane not reliable (global inlier ratio: $rimRatio)');
    }
    if (bottomRatio < minGlobalInlierRatio) {
      throw StateError('Bottom plane not reliable (global inlier ratio: $bottomRatio)');
    }
    if (rimPlane.n.dot(bottomPlane.n).abs() < minPlaneParallelDot) {
      throw StateError('Rim/Bottom planes are not parallel enough.');
    }

    final dFull = (bottomPlane.d - rimPlane.d).abs();
    if (dFull <= 0) {
      throw StateError('Invalid dFull(<=0) from rim/bottom planes.');
    }

    final rimNear = <Vec3>[];
    for (final p in pointsWorld) {
      if (rimPlane.signedDistance(p).abs() <= planeInlierDistance) {
        rimNear.add(p);
      }
    }
    if (rimNear.length < 8) {
      throw StateError('Insufficient rim-near points for XY bounds.');
    }

    Vec3 centroid = const Vec3(0, 0, 0);
    for (final p in rimNear) {
      centroid = centroid + p;
    }
    centroid = centroid / rimNear.length.toDouble();
    final rimOrigin = centroid - rimPlane.n * rimPlane.signedDistance(centroid);

    final ref = rimPlane.n.z.abs() < 0.9 ? const Vec3(0, 0, 1) : const Vec3(1, 0, 0);
    Vec3 u = rimPlane.n.cross(ref).normalized();
    if (u.length == 0) {
      u = rimPlane.n.cross(const Vec3(0, 1, 0)).normalized();
    }
    final v = rimPlane.n.cross(u).normalized();

    final uv = <_UV>[];
    for (final p in rimNear) {
      final d = p - rimOrigin;
      uv.add(_UV(d.dot(u), d.dot(v)));
    }

    double meanU = 0;
    double meanV = 0;
    for (final p in uv) {
      meanU += p.u;
      meanV += p.v;
    }
    meanU /= uv.length;
    meanV /= uv.length;

    double covUU = 0;
    double covUV = 0;
    double covVV = 0;
    for (final p in uv) {
      final du = p.u - meanU;
      final dv = p.v - meanV;
      covUU += du * du;
      covUV += du * dv;
      covVV += dv * dv;
    }
    covUU /= uv.length;
    covUV /= uv.length;
    covVV /= uv.length;

    final theta = 0.5 * atan2(2 * covUV, covUU - covVV);
    final c = cos(theta);
    final s = sin(theta);

    double minA = double.infinity;
    double maxA = -double.infinity;
    double minB = double.infinity;
    double maxB = -double.infinity;
    for (final p in uv) {
      final du = p.u - meanU;
      final dv = p.v - meanV;
      final a = c * du + s * dv;
      final b = -s * du + c * dv;
      minA = min(minA, a);
      maxA = max(maxA, a);
      minB = min(minB, b);
      maxB = max(maxB, b);
    }

    final sizeX = max(0.01, maxA - minA);
    final sizeY = max(0.01, maxB - minB);

    final corners = <Vec3>[
      _fromAB(minA, minB, meanU: meanU, meanV: meanV, c: c, s: s, u: u, v: v, origin: rimOrigin),
      _fromAB(maxA, minB, meanU: meanU, meanV: meanV, c: c, s: s, u: u, v: v, origin: rimOrigin),
      _fromAB(maxA, maxB, meanU: meanU, meanV: meanV, c: c, s: s, u: u, v: v, origin: rimOrigin),
      _fromAB(minA, maxB, meanU: meanU, meanV: meanV, c: c, s: s, u: u, v: v, origin: rimOrigin),
    ];

    return CleanModel(
      rimPlane: rimPlane,
      bottomPlane: bottomPlane,
      sizeX: sizeX,
      sizeY: sizeY,
      dFull: dFull,
      rimRectCornersWorld: corners,
    );
  }

  Plane _normalizePlane(Plane p) {
    final len = p.n.length;
    if (len == 0) {
      throw StateError('Invalid plane normal length.');
    }
    final n = p.n / len;
    final d = p.d / len;
    return Plane(n: n, d: d);
  }

  double _inlierRatio(List<Vec3> points, Plane plane, double threshold) {
    int inliers = 0;
    for (final p in points) {
      if (plane.signedDistance(p).abs() <= threshold) {
        inliers += 1;
      }
    }
    return inliers / points.length;
  }

  Vec3 _fromAB(
    double a,
    double b, {
    required double meanU,
    required double meanV,
    required double c,
    required double s,
    required Vec3 u,
    required Vec3 v,
    required Vec3 origin,
  }) {
    final du = c * a - s * b + meanU;
    final dv = s * a + c * b + meanV;
    return origin + u * du + v * dv;
  }
}

class _UV {
  const _UV(this.u, this.v);
  final double u;
  final double v;
}
