/// Represents an active authenticated Lexivo user session.
class AuthSession {
  const AuthSession({
    required this.name,
    required this.email,
    required this.signedInAt,
  });

  final String name;
  final String email;
  final DateTime signedInAt;

  Map<String, Object?> toJson() => {
        'name': name,
        'email': email,
        'signedInAt': signedInAt.toIso8601String(),
      };

  factory AuthSession.fromJson(Map<String, Object?> json) => AuthSession(
        name: (json['name'] as String?) ?? 'Lexivo Learner',
        email: json['email'] as String,
        signedInAt: DateTime.tryParse((json['signedInAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}
