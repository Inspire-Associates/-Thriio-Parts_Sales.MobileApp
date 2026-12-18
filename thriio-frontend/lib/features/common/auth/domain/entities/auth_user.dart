/// The signed-in Thriio account, as the API describes it.
class AuthUser {
  const AuthUser({
    required this.email,
    this.fullName = '',
    this.role = 'WORKSHOP',
    this.avatarUrl,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    email: json['email'] as String,
    fullName: (json['fullName'] as String?) ?? '',
    role: (json['role'] as String?) ?? '',
    avatarUrl: json['avatarUrl'] as String?,
  );

  final String email;
  final String fullName;

  /// `CUSTOMER`, `WORKSHOP` or `SELLER`.
  final String role;

  /// Profile photo, or null to show [initial].
  final String? avatarUrl;

  Map<String, Object?> toJson() => {
    'email': email,
    'fullName': fullName,
    'role': role,
    'avatarUrl': avatarUrl,
  };

  /// The name, or the email when there is no name.
  String get displayName => fullName.trim().isEmpty ? email : fullName.trim();

  /// First letter of [displayName], for the avatar.
  String get initial => displayName.isEmpty
      ? '?'
      : String.fromCharCode(displayName.runes.first).toUpperCase();
}
