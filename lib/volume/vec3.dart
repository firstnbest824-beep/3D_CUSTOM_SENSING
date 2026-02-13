class Vec3 {
  const Vec3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  Map<String, double> toJson() {
    return <String, double>{
      'x': x,
      'y': y,
      'z': z,
    };
  }
}
