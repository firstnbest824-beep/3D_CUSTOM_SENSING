class AuthenticationApi {
  final DioClient _dio;

  AuthenticationApi(this._dio);

  Future<LoginResponse> signin(String email, String password) async {
    final response = await _dio._dio.post('/auth/signin', data: {
      'email': email,
      'password': password,
    });
    return LoginResponse.fromJson(response.data);
  }

  Future<SignupResponse> signup(String email, String password, String tenantId) async {
    final response = await _dio._dio.post('/auth/signup', data: {
      'email': email,
      'password': password,
      'tenantId': tenantId,
    });
    return SignupResponse.fromJson(response.data);
  }

  Future<RefreshTokenResponse> refreshToken(String refreshToken) async {
    final response = await _dio._dio.post('/auth/refresh-token', data: {
      'refreshToken': refreshToken,
    });
    return RefreshTokenResponse.fromJson(response.data);
  }
}