class CameraView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Camera preview
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    await Provider.of<RalphReviewProvider>(context, listen: false).captureImages();
                  },
                  child: Text('Capture Before'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await Provider.of<RalphReviewProvider>(context, listen: false).compareImages();
                  },
                  child: Text('Compare'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}