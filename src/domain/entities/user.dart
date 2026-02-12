class User {
  final String id;
  final String email;
  final String name;
  final String tenantId;
  final String? token;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.tenantId,
    this.token,
  });

  User copyWith({
    String? id,
    String? email,
    String? name,
    String? tenantId,
    String? token,
  }) =>
      User(
        id: id ?? this.id,
        email: email ?? this.email,
        name: name ?? this.name,
        tenantId: tenantId ?? this.tenantId,
        token: token ?? this.token,
      );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'tenantId': tenantId,
      'token': token,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String,
      email: map['email'] as String,
      name: map['name'] as String,
      tenantId: map['tenantId'] as String,
      token: map['token'] as String?,
    );
  }
}