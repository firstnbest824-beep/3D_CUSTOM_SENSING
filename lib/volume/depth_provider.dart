import 'dart:math';

import 'vec3.dart';

enum ScanPhase {
  dirty,
  clean,
}

abstract class DepthProvider {
  Future<List<Vec3>> samplePoints({
    required ScanPhase phase,
    required int maxPoints,
  });
}

abstract class ResettableDepthProvider {
  void reset();
}

class MockDepthProvider implements DepthProvider, ResettableDepthProvider {
  MockDepthProvider({int? seed})
      : _seedRng = Random(seed ?? DateTime.now().microsecondsSinceEpoch);

  final Random _seedRng;
  int _captureIndex = 0;
  int? _lastSeedUsed;
  ScanPhase? _lastPhase;

  int? get lastSeedUsed => _lastSeedUsed;
  ScanPhase? get lastPhase => _lastPhase;
  int get captureIndex => _captureIndex;

  @override
  Future<List<Vec3>> samplePoints({
    required ScanPhase phase,
    required int maxPoints,
  }) async {
    final int seed = _seedRng.nextInt(1 << 31);
    final Random random = Random(seed);
    _lastSeedUsed = seed;
    _lastPhase = phase;
    _captureIndex += 1;
    return phase == ScanPhase.dirty
        ? _generateDirtyPoints(maxPoints, random)
        : _generateCleanPoints(maxPoints, random);
  }

  @override
  void reset() {
    _captureIndex = 0;
  }

  List<Vec3> _generateDirtyPoints(int maxPoints, Random random) {
    final List<Vec3> points = <Vec3>[];
    const double sizeX = 0.60;
    const double sizeY = 0.25;

    final int floorCount = (maxPoints * 0.5).toInt();
    final int moundCount = (maxPoints * 0.4).toInt();
    final int wallCount = maxPoints - floorCount - moundCount;

    for (int i = 0; i < floorCount; i++) {
      final double x = random.nextDouble() * sizeX;
      final double y = random.nextDouble() * sizeY;
      final double z = random.nextDouble() * 0.004;
      points.add(Vec3(x, y, z));
    }

    const double cx = 0.30;
    const double cy = 0.13;
    const double sigmaX = 0.11;
    const double sigmaY = 0.07;

    for (int i = 0; i < moundCount; i++) {
      final double x = random.nextDouble() * sizeX;
      final double y = random.nextDouble() * sizeY;
      final double dx = (x - cx) / sigmaX;
      final double dy = (y - cy) / sigmaY;
      final double gaussian = exp(-0.5 * (dx * dx + dy * dy));
      final double plateauNoise = 0.01 * random.nextDouble();
      final double z =
          (0.012 + 0.085 * gaussian + plateauNoise).clamp(0.0, 0.14).toDouble();
      points.add(Vec3(x, y, z));
    }

    for (int i = 0; i < wallCount; i++) {
      final bool xWall = random.nextBool();
      final double x = xWall ? (random.nextBool() ? 0.0 : sizeX) : random.nextDouble() * sizeX;
      final double y = xWall ? random.nextDouble() * sizeY : (random.nextBool() ? 0.0 : sizeY);
      final double z = random.nextDouble() * 0.12;
      points.add(Vec3(x, y, z));
    }

    return points;
  }

  List<Vec3> _generateCleanPoints(int maxPoints, Random random) {
    final List<Vec3> points = <Vec3>[];
    const double sizeX = 0.60;
    const double sizeY = 0.25;
    const double sizeZ = 0.18;

    final int floorCount = (maxPoints * 0.7).toInt();
    final int wallCount = maxPoints - floorCount;

    for (int i = 0; i < floorCount; i++) {
      final double x = random.nextDouble() * sizeX;
      final double y = random.nextDouble() * sizeY;
      final double z = random.nextDouble() * 0.003;
      points.add(Vec3(x, y, z));
    }

    for (int i = 0; i < wallCount; i++) {
      final int wall = i % 4;
      double x;
      double y;
      if (wall == 0) {
        x = 0;
        y = random.nextDouble() * sizeY;
      } else if (wall == 1) {
        x = sizeX;
        y = random.nextDouble() * sizeY;
      } else if (wall == 2) {
        x = random.nextDouble() * sizeX;
        y = 0;
      } else {
        x = random.nextDouble() * sizeX;
        y = sizeY;
      }
      final double z = random.nextDouble() * sizeZ;
      points.add(Vec3(x, y, z));
    }

    return points;
  }
}
