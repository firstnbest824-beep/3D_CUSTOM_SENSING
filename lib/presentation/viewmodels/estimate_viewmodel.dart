import 'package:your_app/repository/estimate_repository.dart';
import 'package:your_app/data/models/estimate_request.dart';
import 'package:your_app/domain/image_utils.dart';

class EstimateViewModel with ChangeNotifier {
  final EstimateRepository _repository;
  String? _result;
  bool _isLoading = false;
  String? _error;

  EstimateViewModel(this._repository);

  String? get result => _result;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> estimateImage(Uint8List imageBytes, Map<String, dynamic> metadata) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final compressedImage = await ImageUtils.resizeAndCompressImage(imageBytes);
      final request = EstimateRequest(
        imageBytes: compressedImage,
        metadata: metadata,
      );

      final response = await _repository.postEstimate(request);
      _result = response.result;
    } on Exception catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}