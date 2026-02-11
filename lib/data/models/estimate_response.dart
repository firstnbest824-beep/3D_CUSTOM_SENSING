class EstimateResponse {
  final String result;

  EstimateResponse({required this.result});

  factory EstimateResponse.fromJson(Map<String, dynamic> json) {
    return EstimateResponse(
      result: json['result'],
    );
  }
}