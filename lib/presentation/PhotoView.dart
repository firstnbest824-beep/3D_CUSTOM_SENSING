import 'package:flutter/material.dart';
import 'package:your_app/presentation/PhotoViewModel.dart';

class PhotoView extends StatelessWidget {
  final PhotoViewModel _viewModel;

  const PhotoView(this._viewModel);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_viewModel.capturedPhoto != null)
              Image.memory(
                _viewModel.capturedPhoto!.data.buffer.asUint8List(),
                width: 300,
                height: 300,
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await _viewModel.capturePhoto();
              },
              child: const Text('Capture Photo'),
            ),
            if (_viewModel.isLoading)
              const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}