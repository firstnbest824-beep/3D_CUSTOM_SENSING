class ResponseHandler {
  static Future<T> handleResponse<T>(Future<Response> response) async {
    try {
      final resp = await response;
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        return T.fromJson(resp.data);
      } else if (resp.statusCode >= 400 && resp.statusCode < 500) {
        throw ClientErrorException(resp.data['message']);
      } else {
        throw ServerErrorException(resp.data['message']);
      }
    } catch (e) {
      throw Exception('Request failed: $e');
    }
  }
}