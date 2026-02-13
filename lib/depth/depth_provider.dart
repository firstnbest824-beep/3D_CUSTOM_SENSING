import 'dart:math';

import '../geometry/math_vec3.dart';
import '../scan/scan_phase.dart';

abstract class DepthProvider {
  Future<List<Vec3>> capturePointsWorld({
    required ScanPhase phase,
    required int maxPoints,
  });
}

abstract class ResettableDepthProvider {
  void reset();
}

class MockDepthProvider implements DepthProvider, ResettableDepthProvider {
  MockDepthProvider({int? seed})
      : _rng = Random(seed ?? DateTime.now().microsecondsSinceEpoch);

  final Random _rng;
  int _captureIndex = 0;
  int? _lastSeed;

  int? get lastSeed => _lastSeed;
  int get captureIndex => _captureIndex;

  @override
  Future<List<Vec3>> capturePointsWorld({
    required ScanPhase phase,
    required int maxPoints,
  }) async {
    _captureIndex += 1;
    _lastSeed = _rng.nextInt(1 << 31);
    final random = Random(_lastSeed);

    final points = phase == ScanPhase.afterClean
        ? _generateAfterCleanPoints(random, maxPoints)
        : _generateBeforeDirtyPoints(random, maxPoints);
    return points;
  }

  List<Vec3> _generateBeforeDirtyPoints(Random random, int maxPoints) {
    const sizeX = 0.60;
    const sizeY = 0.25;
    final points = <Vec3>[];
    for (int i = 0; i < maxPoints; i++) {
      final x = random.nextDouble() * sizeX;
      final y = random.nextDouble() * sizeY;
      final dx = (x - 0.3) / 0.11;
      final dy = (y - 0.13) / 0.07;
      final mound = exp(-0.5 * (dx * dx + dy * dy));
      final z = (-0.18 + 0.10 * mound + random.nextDouble() * 0.015)
          .clamp(-0.18, -0.02)
          .toDouble();
      points.add(Vec3(x, y, z));
    }
    return points;
  }

  List<Vec3> _generateAfterCleanPoints(Random random, int maxPoints) {
    const sizeX = 0.60;
    const sizeY = 0.25;
    const dFull = 0.18;
    final points = <Vec3>[];
    final rimCount = (maxPoints * 0.25).round();
    final bottomCount = (maxPoints * 0.45).round();
    final wallCount = maxPoints - rimCount - bottomCount;

    for (int i = 0; i < rimCount; i++) {
      final x = random.nextDouble() * sizeX;
      final y = random.nextDouble() * sizeY;
      final z = (random.nextDouble() - 0.5) * 0.004;
      points.add(Vec3(x, y, z));
    }

    for (int i = 0; i < bottomCount; i++) {
      final x = random.nextDouble() * sizeX;
      final y = random.nextDouble() * sizeY;
      final z = -dFull + (random.nextDouble() - 0.5) * 0.004;
      points.add(Vec3(x, y, z));
    }

    for (int i = 0; i < wallCount; i++) {
      final side = i % 4;
      final z = -dFull + random.nextDouble() * dFull;
      if (side == 0) {
        points.add(Vec3(0.0 + random.nextDouble() * 0.003, random.nextDouble() * sizeY, z));
      } else if (side == 1) {
        points.add(
          Vec3(sizeX - random.nextDouble() * 0.003, random.nextDouble() * sizeY, z),
        );
      } else if (side == 2) {
        points.add(Vec3(random.nextDouble() * sizeX, 0.0 + random.nextDouble() * 0.003, z));
      } else {
        points.add(
          Vec3(random.nextDouble() * sizeX, sizeY - random.nextDouble() * 0.003, z),
        );
      }
    }

    return points;
  }

  @override
  void reset() {
    _captureIndex = 0;
    _lastSeed = null;
  }
}

class ArCoreDepthProvider implements DepthProvider {
  @override
  Future<List<Vec3>> capturePointsWorld({
    required ScanPhase phase,
    required int maxPoints,
  }) {
    throw UnimplementedError('ArCoreDepthProvider platform integration is pending.');
  }
}
