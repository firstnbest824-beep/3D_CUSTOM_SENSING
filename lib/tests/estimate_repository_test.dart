import 'package:test/test.dart';
import 'package:your_app/repository/estimate_repository.dart';
import 'package:your_app/data/dio_client.dart';
import 'package:your_app/data/models/estimate_request.dart';

void main() {
  group('EstimateRepository', () {
    late DioClient dioClient;
    late EstimateRepository repository;

    setUp(() {
      dioClient = DioClient(Dio());
      repository = EstimateRepository(dioClient);
    });

    test('postEstimate should return EstimateResponse', () async {
      final request = EstimateRequest(
        imageBytes: Uint8List.fromList([]),
        metadata: {},
      );

      final response = await repository.postEstimate(request);

      expect(response, isNotNull);
    });
  });
}