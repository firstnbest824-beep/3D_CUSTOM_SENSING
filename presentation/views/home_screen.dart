import 'package:flutter/material.dart';
import 'package:presentation/viewmodels/depth_estimation_viewmodel.dart';
import 'package:rx_notifier/rx_notifier.dart';

class HomeScreen extends StatelessWidget {
  final DepthEstimationViewModel _viewModel;

  const HomeScreen(this._viewModel, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('3D Scanner'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ... 기존 카메라 프리뷰 UI
            if (_viewModel.depthMap != null)
              Image.memory(
                base64Decode(_viewModel.depthMap!),
                width: 300,
                height: 300,
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final image = await takePhoto(); //假设 takePhoto() 함수 구현
                await _viewModel.estimateDepth(image);
              },
              child: const Text('Estimate Depth'),
            ),
          ],
        ),
      ),
    );
  }
}