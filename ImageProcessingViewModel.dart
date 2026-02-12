final _imageQueue = <XFile>[];
bool _isProcessing = false;

Future<void> processImages() async {
  if (!_isProcessing) {
    _isProcessing = true;
    while (_imageQueue.isNotEmpty) {
      final image = _imageQueue.removeAt(0);
      await uploadImage(image);
    }
    _isProcessing = false;
  }
}

Future<void> uploadImage(XFile image) async {
  final isolate = await Isolate.spawn(
    (params) async {
      final bytes = await image.readAsBytes();
      final jpegBytes = await compressToJpeg(bytes, quality: 85);
      await Dio().post('http://your-fastapi-server:8000/upload', data: jpegBytes);
    },
    [image.path],
  );
}