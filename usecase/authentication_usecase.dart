class AuthenticationUseCase {
  final UserRepository _repository;

  AuthenticationUseCase(this._repository);

  Future<UserEntity> login(String email, String password) async {
    return await _repository.login(email, password);
  }

  Future<UserEntity> signup(String email, String password, String tenantId) async {
    return await _repository.signup(email, password, tenantId);
  }

  Future<TokenEntity> refreshToken(String refreshToken) async {
    return await _repository.refreshToken(refreshToken);
  }
}