import 'dart:math';

import 'package:flutter/foundation.dart';

import 'box_model.dart';
import 'vec3.dart';

class QualityMetrics {
  const QualityMetrics({
    required this.insidePointRatio,
    required this.cellCoverage,
  });

  final double insidePointRatio;
  final double cellCoverage;

  bool get isLow => insidePointRatio < 0.6 || cellCoverage < 0.2;

  Map<String, double> toJson() {
    return <String, double>{
      'insidePointRatio': insidePointRatio,
      'cellCoverage': cellCoverage,
    };
  }
}

class HeightMap {
  const HeightMap({
    required this.delta,
    required this.nx,
    required this.ny,
    required this.originX,
    required this.originY,
    required this.maxHeights,
  });

  final double delta;
  final int nx;
  final int ny;
  final double originX;
  final double originY;
  final List<double> maxHeights;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'delta': delta,
      'nx': nx,
      'ny': ny,
      'originX': originX,
      'originY': originY,
      'maxHeights': maxHeights,
    };
  }
}

class VolumeEstimateResult {
  const VolumeEstimateResult({
    required this.volumeCm3,
    required this.heightMap,
    required this.quality,
  });

  final double volumeCm3;
  final HeightMap heightMap;
  final QualityMetrics quality;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'volumeCm3': volumeCm3,
      'heightMap': heightMap.toJson(),
      'quality': quality.toJson(),
    };
  }
}

class VolumeEstimator {
  const VolumeEstimator({
    this.defaultGridDelta = 0.01,
    this.maxCells = 40000,
  });

  final double defaultGridDelta;
  final int maxCells;

  Future<VolumeEstimateResult> estimateVolumeCm3({
    required List<Vec3> dirtyWorldPoints,
    required BoxModel boxModel,
  }) async {
    final double originX = -boxModel.margin;
    final double originY = -boxModel.margin;
    final double widthX = boxModel.sizeX + (2 * boxModel.margin);
    final double widthY = boxModel.sizeY + (2 * boxModel.margin);

    double delta = defaultGridDelta;
    int nx = max(1, (widthX / delta).ceil());
    int ny = max(1, (widthY / delta).ceil());

    final int totalByDefault = nx * ny;
    if (totalByDefault > maxCells) {
      final double area = widthX * widthY;
      delta = sqrt(area / maxCells);
      nx = max(1, (widthX / delta).ceil());
      ny = max(1, (widthY / delta).ceil());

      while (nx * ny > maxCells) {
        delta *= 1.02;
        nx = max(1, (widthX / delta).ceil());
        ny = max(1, (widthY / delta).ceil());
      }
    }

    final int totalCells = nx * ny;
    final List<double> rawHeights = List<double>.filled(totalCells, -1);

    int insideCount = 0;
    final List<Vec3> insideSamples = <Vec3>[];

    for (final Vec3 worldPoint in dirtyWorldPoints) {
      final Vec3 p = boxModel.worldToBox.transform(worldPoint);
      final bool inside = p.x >= originX &&
          p.x <= boxModel.sizeX + boxModel.margin &&
          p.y >= originY &&
          p.y <= boxModel.sizeY + boxModel.margin &&
          p.z >= 0 &&
          p.z <= boxModel.sizeZ;

      if (!inside) {
        continue;
      }

      insideCount += 1;
      if (insideSamples.length < 5) {
        insideSamples.add(p);
      }

      int ix = ((p.x - originX) / delta).floor();
      int iy = ((p.y - originY) / delta).floor();

      if (ix < 0 || iy < 0) {
        continue;
      }
      if (ix >= nx) {
        ix = nx - 1;
      }
      if (iy >= ny) {
        iy = ny - 1;
      }

      final int index = iy * nx + ix;
      if (p.z > rawHeights[index]) {
        rawHeights[index] = p.z;
      }
    }

    final double cellArea = delta * delta;
    int filledCells = 0;
    double volumeM3 = 0;
    final List<double> clampedHeights = List<double>.filled(totalCells, 0);

    for (int i = 0; i < rawHeights.length; i++) {
      final double h = rawHeights[i];
      if (h <= 0) {
        clampedHeights[i] = 0;
        continue;
      }
      final double clamped = h.clamp(0, boxModel.sizeZ).toDouble();
      clampedHeights[i] = clamped;
      filledCells += 1;
      volumeM3 += clamped * cellArea;
    }

    final double insidePointRatio = dirtyWorldPoints.isEmpty
        ? 0
        : insideCount / dirtyWorldPoints.length;
    final double cellCoverage = totalCells == 0 ? 0 : filledCells / totalCells;
    final double rawMaxZ = rawHeights.fold<double>(
      0,
      (double prev, double e) => e > prev ? e : prev,
    );

    if (kDebugMode) {
      debugPrint(
        '[D] totalDirty=${dirtyWorldPoints.length} insideCount=$insideCount '
        'insidePointRatio=${insidePointRatio.toStringAsFixed(4)} '
        'pBoxSamples=${insideSamples.map((p) => "(${p.x.toStringAsFixed(4)},${p.y.toStringAsFixed(4)},${p.z.toStringAsFixed(4)})").toList()}',
      );
      debugPrint(
        '[E] delta=${delta.toStringAsFixed(6)} nx=$nx ny=$ny totalCells=$totalCells '
        'filledCells=$filledCells cellCoverage=${cellCoverage.toStringAsFixed(4)} '
        'rawMaxZ=${rawMaxZ.toStringAsFixed(5)}',
      );
    }

    final HeightMap heightMap = HeightMap(
      delta: delta,
      nx: nx,
      ny: ny,
      originX: originX,
      originY: originY,
      maxHeights: clampedHeights,
    );

    final QualityMetrics quality = QualityMetrics(
      insidePointRatio: insidePointRatio,
      cellCoverage: cellCoverage,
    );

    final double volumeCm3 = volumeM3 * 1000000;
    final double fullVolumeCm3 =
        boxModel.sizeX * boxModel.sizeY * boxModel.sizeZ * 1000000;
    if (kDebugMode) {
      debugPrint(
        '[F] volumeM3=${volumeM3.toStringAsFixed(6)} '
        'volumeCm3=${volumeCm3.toStringAsFixed(2)} '
        'fullVolumeCm3=${fullVolumeCm3.toStringAsFixed(2)} '
        'clampSafe=${volumeCm3 <= fullVolumeCm3 + 1e-6}',
      );
    }

    return VolumeEstimateResult(
      volumeCm3: volumeCm3,
      heightMap: heightMap,
      quality: quality,
    );
  }
}
