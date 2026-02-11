class MiDaSResponse {
  final String depthMap; // depth_map 이미지 URL 또는 Base64 인코딩

  MiDaSResponse({required this.depthMap});

  factory MiDaSResponse.fromJson(Map<String, dynamic> json) {
    return MiDaSResponse(
      depthMap: json['depth_map'],
    );
  }
}