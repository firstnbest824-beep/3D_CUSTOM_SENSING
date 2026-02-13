import 'dart:math';

import 'package:flutter/foundation.dart';

import '../scan/scan_data.dart';

class DirtyGridBuilder {
  const DirtyGridBuilder();

  HeightGrid build({
    required List<DirtyProjectedPoint> projected,
    required double sizeX,
    required double sizeY,
    double delta = 0.01,
    int maxCells = 40000,
  }) {
    double d = delta.clamp(0.005, 0.05).toDouble();
    int nx = max(1, (sizeX / d).ceil());
    int ny = max(1, (sizeY / d).ceil());
    int cells = nx * ny;

    while (cells > maxCells) {
      final scale = sqrt(cells / maxCells);
      d = (d * scale).clamp(0.005, 0.05).toDouble();
      nx = max(1, (sizeX / d).ceil());
      ny = max(1, (sizeY / d).ceil());
      cells = nx * ny;
      if (d >= 0.05) {
        break;
      }
    }

    final minD = List<double>.filled(cells, double.infinity);
    final halfX = sizeX / 2;
    final halfY = sizeY / 2;

    for (final p in projected) {
      final ax = p.a + halfX;
      final by = p.b + halfY;
      final ix = (ax / d).floor();
      final iy = (by / d).floor();
      if (ix < 0 || iy < 0 || ix >= nx || iy >= ny) {
        continue;
      }
      final index = iy * nx + ix;
      if (p.d < minD[index]) {
        minD[index] = p.d;
      }
    }

    int filled = 0;
    double minVal = double.infinity;
    double maxVal = -double.infinity;
    double sumVal = 0;
    for (final value in minD) {
      if (!value.isFinite) {
        continue;
      }
      filled += 1;
      minVal = min(minVal, value);
      maxVal = max(maxVal, value);
      sumVal += value;
    }
    final coverage = cells == 0 ? 0.0 : filled / cells;
    final meanVal = filled == 0 ? null : sumVal / filled;
    final minStat = filled == 0 ? null : minVal;
    final maxStat = filled == 0 ? null : maxVal;

    if (kDebugMode) {
      debugPrint(
        '[GRID] delta=${d.toStringAsFixed(5)} nx=$nx ny=$ny cells=$cells '
        'filled=$filled coverage=${coverage.toStringAsFixed(4)} projected=${projected.length}',
      );
      if (filled > 0) {
        debugPrint(
          '[GRID] minD(min/mean/max)=(${minVal.toStringAsFixed(4)},'
          '${meanVal!.toStringAsFixed(4)},${maxVal.toStringAsFixed(4)})',
        );
      } else {
        debugPrint('[GRID] minD(min/mean/max)=(n/a,n/a,n/a)');
      }
    }

    return HeightGrid(
      delta: d,
      nx: nx,
      ny: ny,
      minD: minD,
      filledCells: filled,
      coverage: coverage,
      minMinD: minStat,
      meanMinD: meanVal,
      maxMinD: maxStat,
    );
  }
}
