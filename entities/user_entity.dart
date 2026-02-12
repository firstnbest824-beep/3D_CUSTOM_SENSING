class UserEntity {
  final String id;
  final String email;
  final String tenantId;

  UserEntity({
    required this.id,
    required this.email,
    required this.tenantId,
  });
}

class TokenEntity {
  final String token;
  final String refreshToken;
  final DateTime expiresAt;

  TokenEntity({
    required this.token,
    required this.refreshToken,
    required this.expiresAt,
  });

  bool get isValid => DateTime.now().isBefore(expiresAt);
}