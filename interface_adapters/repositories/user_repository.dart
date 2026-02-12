abstract class UserRepository {
  Future<UserEntity> login(String email, String password);
  Future<UserEntity> signup(String email, String password, String tenantId);
  Future<TokenEntity> refreshToken(String refreshToken);
}

class AuthUserRepository implements UserRepository {
  final RemoteAuthenticationDataSource _dataSource;

  AuthUserRepository(this._dataSource);

  @override
  Future<UserEntity> login(String email, String password) async {
    final response = await _dataSource.login(email, password);
    return UserEntity(
      id: response.id,
      email: response.email,
      tenantId: response.tenantId,
    );
  }

  @override
  Future<UserEntity> signup(String email, String password, String tenantId) async {
    final response = await _dataSource.signup(email, password, tenantId);
    return UserEntity(
      id: response.id,
      email: response.email,
      tenantId: response.tenantId,
    );
  }

  @override
  Future<TokenEntity> refreshToken(String refreshToken) async {
    final response = await _dataSource.refreshToken(refreshToken);
    return TokenEntity(
      token: response.token,
      refreshToken: response.refreshToken,
      expiresAt: response.expiresAt,
    );
  }
}