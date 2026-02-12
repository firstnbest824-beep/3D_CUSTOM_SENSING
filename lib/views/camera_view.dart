import 'package:camera/camera.dart';
import 'package:domain/data sources/analysis_data_source.dart';
import 'package:presentation/viewmodels/analysis_viewmodel.dart';

class CameraView extends StatefulWidget {
  @override
  _CameraViewState createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  CameraController? _controller;
  final AnalysisViewModel _viewModel;

  _CameraViewState(this._viewModel);

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<XFile> capture() async {
    if (_controller == null) return null!;
    final captureTime = DateTime.now();
    final image = await _controller!.takePicture();
    final data = CameraCaptureData(
      imageStream: image.path,
      captureTime: captureTime,
    );
    await _viewModel.startAnalysis(data);
    return image;
  }

  @override
  Widget build(BuildContext context) {
    return CameraPreview(_controller!);
  }
}