class EstimateRequest {
  final List<int> imageBytes;
  final Map<String, dynamic> metadata;

  EstimateRequest({
    required this.imageBytes,
    required this.metadata,
  });

  factory EstimateRequest.fromJson(Map<String, dynamic> json) {
    return EstimateRequest(
      imageBytes: json['imageBytes'],
      metadata: json['metadata'],
    );
  }
}