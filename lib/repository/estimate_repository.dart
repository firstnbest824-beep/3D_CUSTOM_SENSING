import 'package:your_app/data/dio_client.dart';
import 'package:your_app/data/models/estimate_request.dart';
import 'package:your_app/data/models/estimate_response.dart';

class EstimateRepository {
  final DioClient _dioClient;

  EstimateRepository(this._dioClient);

  Future<EstimateResponse> postEstimate(EstimateRequest request) async {
    return await _dioClient.postEstimate(request);
  }
}