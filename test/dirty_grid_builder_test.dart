import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_app/geometry/dirty_grid_builder.dart';
import 'package:scanner_app/scan/scan_data.dart';

void main() {
  const builder = DirtyGridBuilder();

  test('case1 uniform projected distribution yields usable coverage and stats', () {
    final random = Random(101);
    final projected = <DirtyProjectedPoint>[];
    for (int i = 0; i < 6000; i++) {
      projected.add(
        DirtyProjectedPoint(
          -0.3 + random.nextDouble() * 0.6,
          -0.125 + random.nextDouble() * 0.25,
          0.05 + random.nextDouble() * 0.07,
        ),
      );
    }

    final grid = builder.build(
      projected: projected,
      sizeX: 0.6,
      sizeY: 0.25,
      delta: 0.01,
    );
    print(
      '[G1] delta=${grid.delta} nx=${grid.nx} ny=${grid.ny} filled=${grid.filledCells} '
      'coverage=${grid.coverage.toStringAsFixed(4)} '
      'min/mean/max=${grid.minMinD}/${grid.meanMinD}/${grid.maxMinD}',
    );
    expect(grid.filledCells, greaterThan(0));
    expect(grid.coverage, greaterThanOrEqualTo(0.2));
    expect(grid.minMinD, inInclusiveRange(0.05, 0.12));
    expect(grid.meanMinD, inInclusiveRange(0.05, 0.12));
    expect(grid.maxMinD, inInclusiveRange(0.05, 0.12));
  });

  test('case2 single point fills exactly one cell', () {
    final projected = <DirtyProjectedPoint>[
      const DirtyProjectedPoint(0.0, 0.0, 0.087),
    ];
    final grid = builder.build(
      projected: projected,
      sizeX: 0.6,
      sizeY: 0.25,
      delta: 0.01,
    );
    print(
      '[G2] nx=${grid.nx} ny=${grid.ny} filled=${grid.filledCells} '
      'coverage=${grid.coverage.toStringAsFixed(6)} min/mean/max=${grid.minMinD}/${grid.meanMinD}/${grid.maxMinD}',
    );
    expect(grid.filledCells, 1);
    expect(grid.coverage, closeTo(1 / (grid.nx * grid.ny), 1e-12));
    expect(grid.minMinD, closeTo(0.087, 1e-12));
    expect(grid.meanMinD, closeTo(0.087, 1e-12));
    expect(grid.maxMinD, closeTo(0.087, 1e-12));
  });

  test('case3 maxCells guard increases delta for large size', () {
    final random = Random(303);
    final projected = <DirtyProjectedPoint>[];
    for (int i = 0; i < 12000; i++) {
      projected.add(
        DirtyProjectedPoint(
          -3.0 + random.nextDouble() * 6.0,
          -1.25 + random.nextDouble() * 2.5,
          0.03 + random.nextDouble() * 0.15,
        ),
      );
    }
    final grid = builder.build(
      projected: projected,
      sizeX: 6.0,
      sizeY: 2.5,
      delta: 0.005,
      maxCells: 40000,
    );
    print(
      '[G3] delta=${grid.delta.toStringAsFixed(5)} nx=${grid.nx} ny=${grid.ny} '
      'cells=${grid.nx * grid.ny} filled=${grid.filledCells} coverage=${grid.coverage.toStringAsFixed(4)}',
    );
    expect(grid.nx * grid.ny, lessThanOrEqualTo(40000));
    expect(grid.delta, greaterThanOrEqualTo(0.005));
  });

  test('Test A: index mapping boundaries', () {
    const sizeX = 0.60;
    const sizeY = 0.25;
    const delta = 0.01;
    final points = <DirtyProjectedPoint>[
      const DirtyProjectedPoint(-0.30 + 0.0001, 0.0, 0.08),
      const DirtyProjectedPoint(0.30 - 0.0001, 0.0, 0.08),
      const DirtyProjectedPoint(0.0, -0.125 + 0.0001, 0.08),
      const DirtyProjectedPoint(0.0, 0.125 - 0.0001, 0.08),
    ];
    final grid = builder.build(
      projected: points,
      sizeX: sizeX,
      sizeY: sizeY,
      delta: delta,
    );
    expect(grid.nx, 60);
    expect(grid.ny, 25);

    int mapIndex(DirtyProjectedPoint p) {
      final ax = p.a + sizeX / 2;
      final by = p.b + sizeY / 2;
      final ix = (ax / grid.delta).floor();
      final iy = (by / grid.delta).floor();
      return iy * grid.nx + ix;
    }

    final ixLeft = ((points[0].a + sizeX / 2) / grid.delta).floor();
    final ixRight = ((points[1].a + sizeX / 2) / grid.delta).floor();
    final iyBottom = ((points[2].b + sizeY / 2) / grid.delta).floor();
    final iyTop = ((points[3].b + sizeY / 2) / grid.delta).floor();
    print(
      '[GA] ixLeft=$ixLeft ixRight=$ixRight iyBottom=$iyBottom iyTop=$iyTop nx=${grid.nx} ny=${grid.ny}',
    );
    expect(ixLeft, 0);
    expect(ixRight, grid.nx - 1);
    expect(iyBottom, 0);
    expect(iyTop, grid.ny - 1);

    for (final p in points) {
      final idx = mapIndex(p);
      expect(grid.minD[idx].isFinite, isTrue);
    }
  });

  test('Test B: minD aggregation in same cell', () {
    final points = <DirtyProjectedPoint>[
      const DirtyProjectedPoint(0.0, 0.0, 0.12),
      const DirtyProjectedPoint(0.0, 0.0, 0.05),
    ];
    final grid = builder.build(
      projected: points,
      sizeX: 0.6,
      sizeY: 0.25,
      delta: 0.01,
    );
    final ix = ((0.0 + 0.6 / 2) / grid.delta).floor();
    final iy = ((0.0 + 0.25 / 2) / grid.delta).floor();
    final idx = iy * grid.nx + ix;
    print('[GB] cell($ix,$iy) minD=${grid.minD[idx]}');
    expect(grid.minD[idx], closeTo(0.05, 1e-6));
  });

  test('Test C: empty projected yields safe empty grid state', () {
    final grid = builder.build(
      projected: const <DirtyProjectedPoint>[],
      sizeX: 0.6,
      sizeY: 0.25,
      delta: 0.01,
    );
    print(
      '[GC] cells=${grid.nx * grid.ny} filled=${grid.filledCells} coverage=${grid.coverage} '
      'minStats=${grid.minMinD}/${grid.meanMinD}/${grid.maxMinD}',
    );
    expect(grid.filledCells, 0);
    expect(grid.coverage, 0.0);
    expect(grid.minMinD, isNull);
    expect(grid.meanMinD, isNull);
    expect(grid.maxMinD, isNull);
    expect(grid.minD.every((v) => v == double.infinity), isTrue);
  });

  test('Test D: effective size sanity + maxCells', () {
    final grid = builder.build(
      projected: const <DirtyProjectedPoint>[],
      sizeX: 6.0,
      sizeY: 2.5,
      delta: 0.005,
      maxCells: 40000,
    );
    final effectiveX = grid.nx * grid.delta;
    final effectiveY = grid.ny * grid.delta;
    final errX = (effectiveX - 6.0).abs() / 6.0;
    final errY = (effectiveY - 2.5).abs() / 2.5;
    print(
      '[GD] delta=${grid.delta.toStringAsFixed(5)} nx=${grid.nx} ny=${grid.ny} '
      'cells=${grid.nx * grid.ny} effX=${effectiveX.toStringAsFixed(4)} effY=${effectiveY.toStringAsFixed(4)} '
      'errX=${(errX * 100).toStringAsFixed(2)}% errY=${(errY * 100).toStringAsFixed(2)}%',
    );
    if (errX > 0.05 || errY > 0.05) {
      print('[GD-WARN] effective grid size deviation over 5%');
    }
    expect(grid.nx * grid.ny, lessThanOrEqualTo(40000));
    expect(grid.delta, inInclusiveRange(0.005, 0.05));
    expect(errX, lessThanOrEqualTo(0.10));
    expect(errY, lessThanOrEqualTo(0.10));
  });
}
