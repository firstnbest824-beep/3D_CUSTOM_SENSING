class RalphReviewProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  void init() {
    // Initialize any necessary variables
  }

  Future<void> captureImages() async {
    _isLoading = true;
    notifyListeners();
    try {
      await CaptureAndCompareImagesUseCase().captureImages();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> compareImages() async {
    _isLoading = true;
    notifyListeners();
    try {
      await CaptureAndCompareImagesUseCase().compareImages();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}