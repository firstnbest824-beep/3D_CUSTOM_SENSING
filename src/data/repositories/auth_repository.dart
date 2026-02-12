import '../../domain/entities/user.dart';
import '../datasources/local/auth_local_data_source.dart';
import '../datasources/remote/auth_remote_data_source.dart';

class AuthenticationRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  AuthenticationRepository(this._remoteDataSource, this._localDataSource);

  Future<User> login(String email, String password) async {
    final user = await _remoteDataSource.login(email, password);
    await _localDataSource.setToken(user.token ?? '');
    await _localDataSource.setCurrentUser(user);
    return user;
  }

  Future<User> signup(String email, String name, String password, String tenantId) async {
    final user = await _remoteDataSource.signup(email, name, password, tenantId);
    await _localDataSource.setToken(user.token ?? '');
    await _localDataSource.setCurrentUser(user);
    return user;
  }

  Future<void> logout() async {
    final token = await _localDataSource.getToken();
    if (token != null) {
      await _remoteDataSource.logout(token);
    }
    await _localDataSource.removeToken();
    await _localDataSource.removeCurrentUser();
  }

  Future<String> refreshToken(String token) async {
    final newToken = await _remoteDataSource.refreshToken(token);
    await _localDataSource.setToken(newToken);
    return newToken;
  }
}