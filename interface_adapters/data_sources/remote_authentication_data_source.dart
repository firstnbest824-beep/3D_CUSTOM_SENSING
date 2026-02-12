class RemoteAuthenticationDataSource {
  final Dio _dio;

  RemoteAuthenticationDataSource(this._dio);

  Future<LoginResponse> login(String email, String password) async {
    final response = await _dio.post('/auth/signin', data: {
      'email': email,
      'password': password,
    });
    return LoginResponse.fromJson(response.data);
  }

  Future<SignupResponse> signup(String email, String password, String tenantId) async {
    final response = await _dio.post('/auth/signup', data: {
      'email': email,
      'password': password,
      'tenantId': tenantId,
    });
    return SignupResponse.fromJson(response.data);
  }

  Future<RefreshTokenResponse> refreshToken(String refreshToken) async {
    final response = await _dio.post('/auth/refresh-token', data: {
      'refreshToken': refreshToken,
    });
    return RefreshTokenResponse.fromJson(response.data);
  }
}

class LoginResponse {
  final String id;
  final String email;
  final String tenantId;
  final TokenEntity token;

  LoginResponse({
    required this.id,
    required this.email,
    required this.tenantId,
    required this.token,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      id: json['id'],
      email: json['email'],
      tenantId: json['tenantId'],
      token: TokenEntity(
        token: json['token'],
        refreshToken: json['refreshToken'],
        expiresAt: DateTime.parse(json['expiresAt']),
      ),
    );
  }
}

class SignupResponse {
  final String id;
  final String email;
  final String tenantId;
  final TokenEntity token;

  SignupResponse({
    required this.id,
    required this.email,
    required this.tenantId,
    required this.token,
  });

  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(
      id: json['id'],
      email: json['email'],
      tenantId: json['tenantId'],
      token: TokenEntity(
        token: json['token'],
        refreshToken: json['refreshToken'],
        expiresAt: DateTime.parse(json['expiresAt']),
      ),
    );
  }
}

class RefreshTokenResponse {
  final String token;
  final String refreshToken;
  final DateTime expiresAt;

  RefreshTokenResponse({
    required this.token,
    required this.refreshToken,
    required this.expiresAt,
  });

  factory RefreshTokenResponse.fromJson(Map<String, dynamic> json) {
    return RefreshTokenResponse(
      token: json['token'],
      refreshToken: json['refreshToken'],
      expiresAt: DateTime.parse(json['expiresAt']),
    );
  }
}