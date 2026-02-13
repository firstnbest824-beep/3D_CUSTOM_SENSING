import 'package:flutter/foundation.dart';

import '../scan/scan_data.dart';

class DirtyVolumeEstimator {
  const DirtyVolumeEstimator();

  double estimateVolumeCm3({
    required HeightGrid grid,
    required double dFull,
  }) {
    if (dFull <= 0) {
      throw StateError('dFull must be > 0');
    }

    final cellArea = grid.delta * grid.delta;
    double volumeM3 = 0.0;
    int usedCells = 0;

    for (final minD in grid.minD) {
      if (!minD.isFinite) {
        continue;
      }
      final h = (dFull - minD).clamp(0.0, dFull).toDouble();
      volumeM3 += h * cellArea;
      usedCells += 1;
    }

    final volumeCm3 = volumeM3.isFinite ? volumeM3 * 1000000.0 : 0.0;

    final effectiveX = grid.nx * grid.delta;
    final effectiveY = grid.ny * grid.delta;
    final fullCm3 = effectiveX * effectiveY * dFull * 1000000.0;
    final capped = volumeCm3.isFinite ? volumeCm3.clamp(0.0, fullCm3).toDouble() : 0.0;

    if (kDebugMode) {
      final fillRatio = fullCm3 > 0 ? capped / fullCm3 : 0.0;
      debugPrint(
        '[VOL] delta=${grid.delta.toStringAsFixed(5)} nx=${grid.nx} ny=${grid.ny} '
        'coverage=${grid.coverage.toStringAsFixed(4)} usedCells=$usedCells '
        'dFull=${dFull.toStringAsFixed(4)} volumeCm3=${capped.toStringAsFixed(1)} '
        'fullCm3=${fullCm3.toStringAsFixed(1)} fillRatio=${fillRatio.toStringAsFixed(4)}',
      );
      if (grid.minMinD != null && grid.meanMinD != null && grid.maxMinD != null) {
        debugPrint(
          '[VOL] minD(min/mean/max)='
          '${grid.minMinD!.toStringAsFixed(4)}/'
          '${grid.meanMinD!.toStringAsFixed(4)}/'
          '${grid.maxMinD!.toStringAsFixed(4)}',
        );
      } else {
        debugPrint('[VOL] minD stats: null (no filled cells)');
      }
    }

    return capped;
  }
}
