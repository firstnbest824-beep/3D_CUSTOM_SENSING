class Repository {
  final NetworkService _networkService;

  Repository(this._networkService);

  Future<void> sendData() async {
    try {
      final Response response = await _networkService.post('endpoint', data);
      // Handle response
    } on DioError catch (e) {
      // Handle error
    }
  }
}