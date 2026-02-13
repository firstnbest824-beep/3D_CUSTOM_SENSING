import 'vec3.dart';

class Matrix4 {
  Matrix4(List<double> values) : _m = List<double>.from(values) {
    if (_m.length != 16) {
      throw ArgumentError('Matrix4 requires 16 values');
    }
  }

  final List<double> _m;

  factory Matrix4.identity() {
    return Matrix4(<double>[
      1, 0, 0, 0,
      0, 1, 0, 0,
      0, 0, 1, 0,
      0, 0, 0, 1,
    ]);
  }

  Vec3 transform(Vec3 p) {
    final double x = _m[0] * p.x + _m[1] * p.y + _m[2] * p.z + _m[3];
    final double y = _m[4] * p.x + _m[5] * p.y + _m[6] * p.z + _m[7];
    final double z = _m[8] * p.x + _m[9] * p.y + _m[10] * p.z + _m[11];
    final double w = _m[12] * p.x + _m[13] * p.y + _m[14] * p.z + _m[15];

    if (w == 0) {
      return Vec3(x, y, z);
    }

    return Vec3(x / w, y / w, z / w);
  }

  List<double> toList() => List<double>.from(_m);

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'values': toList(),
    };
  }
}
