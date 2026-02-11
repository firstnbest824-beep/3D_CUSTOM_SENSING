import 'package:flutter/material.dart';
import 'package:your_app/presentation/viewmodels/estimate_viewmodel.dart';

class CameraView extends StatefulWidget {
  @override
  _CameraViewState createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  final _viewModel = EstimateViewModel(EstimateRepository(DioClient(Dio())));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Camera preview widget
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 0,
            child: CameraPreview(),
          ),
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      // Handle capture logic
                      final imageBytes = await captureImage();
                      _viewModel.estimateImage(imageBytes, {});
                    },
                    child: Text('Capture'),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () async {
                      // Handle estimate logic
                      final imageBytes = await captureImage();
                      _viewModel.estimateImage(imageBytes, {});
                    },
                    child: Text('Estimate'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}