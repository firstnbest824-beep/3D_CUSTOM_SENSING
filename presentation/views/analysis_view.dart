import 'package:flutter/material.dart';
import 'package:presentation/viewmodels/analysis_viewmodel.dart';

class AnalysisView extends StatelessWidget {
  final AnalysisViewModel _viewModel;

  AnalysisView(this._viewModel);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: () async {
            // Assume captureData is available
            await _viewModel.startAnalysis(captureData);
          },
          child: Text('Analyze'),
        ),
        Text(_viewModel.latency),
        if (_viewModel.isProcessing)
          CircularProgressIndicator(),
        if (_viewModel.error != null)
          Text(_viewModel.error!),
      ],
    );
  }
}