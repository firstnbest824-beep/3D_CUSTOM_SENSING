import 'package:presentation/usecases/depth_estimation_usecase.dart';
import 'package:rx_notifier/rx_notifier.dart';

class DepthEstimationViewModel extends ViewModel {
  final DepthEstimationUseCase _useCase;

  DepthEstimationViewModel(this._useCase);

  final _depthMap = Rxn<String>();
  final _isLoading = Rx<bool>(false);
  final _error = Rxn<String>();

  String? get depthMap => _depthMap.value;

  bool get isLoading => _isLoading.value;
  String? get error => _error.value;

  Future<void> estimateDepth(File image) async {
    _isLoading.value = true;
    _error.value = null;

    final result = await _useCase(image);

    _isLoading.value = false;

    result.when(
      (depthMap) {
        _depthMap.value = depthMap;
      },
      (failure) {
        _error.value = failure.message;
      },
    );
  }
}