class ImageReplicationViewModel with ChangeNotifier {
  final _useCase = ImageReplicationUseCase(ImageRepository(NetworkProvider()));

  final _resultStream = BehaviorSubject<InferenceResultModel?>.seeded(null);
  final _loadingStream = BehaviorSubject<bool>.seeded(false);

  Stream<InferenceResultModel?> get resultStream => _resultStream.stream;
  Stream<bool> get loadingStream => _loadingStream.stream;

  void replicateImage(ImageModel image) async {
    _loadingStream.add(true);
    try {
      final result = await _useCase.replicateImage(image);
      _resultStream.add(result);
    } catch (e) {
      _resultStream.addError(e);
    } finally {
      _loadingStream.add(false);
    }
  }
}