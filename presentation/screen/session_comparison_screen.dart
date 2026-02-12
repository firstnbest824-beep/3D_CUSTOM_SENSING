import 'package:flutter/material.dart';

class SessionComparisonScreen extends StatelessWidget {
  final SessionComparisonViewModel _viewModel;

  const SessionComparisonScreen(this._viewModel);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Comparison'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                await _viewModel.compareSession('current_session_id');
              },
              child: const Text('Compare Session'),
            ),
            const SizedBox(height: 20),
            StreamBuilder<String?>(
              stream: _viewModel.result,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Text('Result: ${snapshot.data}');
                }
                return const Text('Waiting for result...');
              },
            ),
          ],
        ),
      ),
    );
  }
}