class Session {
  final String sessionId;
  final String expiresAt;

  Session({required this.sessionId, required this.expiresAt});

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      sessionId: json['sessionId'],
      expiresAt: json['expiresAt'],
    );
  }
}