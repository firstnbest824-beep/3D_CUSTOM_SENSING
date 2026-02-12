class ImageReplicationPage extends StatefulWidget {
  @override
  _ImageReplicationPageState createState() => _ImageReplicationPageState();
}

class _ImageReplicationPageState extends State<ImageReplicationPage> {
  final _viewModel = ImageReplicationViewModel();
  Uint8List? _imageData;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          NativeCameraView(),
          StreamBuilder<bool>(
            stream: _viewModel.loadingStream,
            builder: (context, snapshot) {
              if (snapshot.data == true) {
                return Center(child: CircularProgressIndicator());
              }
              return Container();
            },
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: ElevatedButton(
              onPressed: () async {
                if (_imageData != null) {
                  final image = ImageModel.fromBytes(
                    bytes: _imageData!,
                    width: 1920,
                    height: 1080,
                  );
                  await _viewModel.replicateImage(image);
                }
              },
              child: Text('Replicate'),
            ),
          ),
        ],
      ),
    );
  }
}