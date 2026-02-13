import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_app/volume/matrix4.dart';
import 'package:scanner_app/volume/vec3.dart';

void main() {
  test('translation uses row-major m03/m13/m23 slots', () {
    final matrix = Matrix4(<double>[
      1, 0, 0, 10,
      0, 1, 0, 20,
      0, 0, 1, 30,
      0, 0, 0, 1,
    ]);

    final transformed = matrix.transform(const Vec3(1, 2, 3));

    expect(transformed.x, 11);
    expect(transformed.y, 22);
    expect(transformed.z, 33);
  });

  test('90deg Z rotation follows row-major multiplication', () {
    final matrix = Matrix4(<double>[
      0, -1, 0, 0,
      1, 0, 0, 0,
      0, 0, 1, 0,
      0, 0, 0, 1,
    ]);

    final transformed = matrix.transform(const Vec3(1, 0, 0));

    expect(transformed.x, closeTo(0.0, 1e-9));
    expect(transformed.y, closeTo(1.0, 1e-9));
    expect(transformed.z, closeTo(0.0, 1e-9));
  });
}
