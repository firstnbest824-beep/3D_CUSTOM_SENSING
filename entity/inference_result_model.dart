class InferenceResultModel {
  final String resultData;
  final double confidence;
  final double processingTime;

  InferenceResultModel({
    required this.resultData,
    required this.confidence,
    required this.processingTime,
  });

  factory InferenceResultModel.fromJson(Map<String, dynamic> json) {
    return InferenceResultModel(
      resultData: json['result_data'],
      confidence: json['confidence'],
      processingTime: json['processing_time'],
    );
  }
}