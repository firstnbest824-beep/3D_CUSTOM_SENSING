class RemoteScanDataSource {
  final HTTPClient _httpClient;

  RemoteScanDataSource(this._httpClient);

  Future<ScanResult> scan(ScanRequest request) async {
    final response = await _httpClient.post('/scan', request.toJson());
    return ScanResult.fromJson(response);
  }
}