import 'dart:math';

class Vec3 {
  const Vec3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  Vec3 operator +(Vec3 other) => Vec3(x + other.x, y + other.y, z + other.z);
  Vec3 operator -(Vec3 other) => Vec3(x - other.x, y - other.y, z - other.z);
  Vec3 operator *(double s) => Vec3(x * s, y * s, z * s);
  Vec3 operator /(double s) => Vec3(x / s, y / s, z / s);

  double dot(Vec3 other) => x * other.x + y * other.y + z * other.z;
  Vec3 cross(Vec3 other) => Vec3(
        y * other.z - z * other.y,
        z * other.x - x * other.z,
        x * other.y - y * other.x,
      );

  double get length => sqrt(dot(this));

  Vec3 normalized() {
    final len = length;
    if (len == 0) {
      return const Vec3(0, 0, 0);
    }
    return this / len;
  }

  Map<String, double> toJson() => <String, double>{'x': x, 'y': y, 'z': z};

  @override
  String toString() => '(${x.toStringAsFixed(4)}, ${y.toStringAsFixed(4)}, ${z.toStringAsFixed(4)})';
}

class Matrix4 {
  Matrix4(List<double> values) : _m = List<double>.from(values) {
    if (_m.length != 16) {
      throw ArgumentError('Matrix4 requires 16 values');
    }
  }

  final List<double> _m;

  factory Matrix4.identity() => Matrix4(<double>[
        1, 0, 0, 0,
        0, 1, 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1,
      ]);

  Vec3 transform(Vec3 p) {
    final x = _m[0] * p.x + _m[1] * p.y + _m[2] * p.z + _m[3];
    final y = _m[4] * p.x + _m[5] * p.y + _m[6] * p.z + _m[7];
    final z = _m[8] * p.x + _m[9] * p.y + _m[10] * p.z + _m[11];
    final w = _m[12] * p.x + _m[13] * p.y + _m[14] * p.z + _m[15];
    if (w == 0) {
      return Vec3(x, y, z);
    }
    return Vec3(x / w, y / w, z / w);
  }

  List<double> toList() => List<double>.from(_m);

  Map<String, dynamic> toJson() => <String, dynamic>{'values': toList()};

  static Matrix4 fromAxesAndOrigin({
    required Vec3 xAxis,
    required Vec3 yAxis,
    required Vec3 zAxis,
    required Vec3 origin,
  }) {
    return Matrix4(<double>[
      xAxis.x, yAxis.x, zAxis.x, origin.x,
      xAxis.y, yAxis.y, zAxis.y, origin.y,
      xAxis.z, yAxis.z, zAxis.z, origin.z,
      0, 0, 0, 1,
    ]);
  }

  static Matrix4 worldToFrame({
    required Vec3 xAxis,
    required Vec3 yAxis,
    required Vec3 zAxis,
    required Vec3 origin,
  }) {
    final tx = -xAxis.dot(origin);
    final ty = -yAxis.dot(origin);
    final tz = -zAxis.dot(origin);
    return Matrix4(<double>[
      xAxis.x, xAxis.y, xAxis.z, tx,
      yAxis.x, yAxis.y, yAxis.z, ty,
      zAxis.x, zAxis.y, zAxis.z, tz,
      0, 0, 0, 1,
    ]);
  }
}
