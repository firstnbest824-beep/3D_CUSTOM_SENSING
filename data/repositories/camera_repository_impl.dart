class CameraRepositoryImpl implements CameraRepository {
  final CameraDataSource _dataSource;

  CameraRepositoryImpl(this._dataSource);

  @override
  Future<void> captureImage(Metadata metadata) async {
    await _dataSource.captureImageWithMetadata(metadata);
  }
}