import 'package:test/test.dart';
import 'package:your_app/presentation/viewmodels/estimate_viewmodel.dart';
import 'package:your_app/repository/estimate_repository.dart';
import 'package:your_app/data/dio_client.dart';

void main() {
  group('EstimateViewModel', () {
    late EstimateViewModel viewModel;

    setUp(() {
      final dioClient = DioClient(Dio());
      final repository = EstimateRepository(dioClient);
      viewModel = EstimateViewModel(repository);
    });

    test('estimateImage should update result when successful', () async {
      await viewModel.estimateImage(Uint8List.fromList([]), {});

      expect(viewModel.result, isNotNull);
    });

    test('estimateImage should handle errors', () async {
      await expectLater(
        () async => await viewModel.estimateImage(Uint8List.fromList([]), {}),
        throwsException,
      );
    });
  });
}