/// The signed-in Thriio account, as the API describes it.
class AuthUser {
  const AuthUser({
    required this.email,
    this.fullName = '',
    this.role = 'WORKSHOP',
    this.avatarUrl,
    this.sellerVerified = false,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    email: json['email'] as String,
    fullName: (json['fullName'] as String?) ?? '',
    role: (json['role'] as String?) ?? '',
    avatarUrl: json['avatarUrl'] as String?,
    sellerVerified: json['sellerVerified'] as bool? ?? false,
  );

  final String email;
  final String fullName;

  /// `CUSTOMER`, `WORKSHOP` or `SELLER`.
  final String role;

  /// Profile photo, or null to show [initial].
  final String? avatarUrl;

  /// Whether the admin has verified this seller. Read from the seller's
  /// application, so it is false until the app has checked.
  final bool sellerVerified;

  /// A seller the admin has verified: the only sellers who get the seller
  /// dashboard. Everyone else sees the marketplace.
  bool get isVerifiedSeller => role == 'SELLER' && sellerVerified;

  Map<String, Object?> toJson() => {
    'email': email,
    'fullName': fullName,
    'role': role,
    'avatarUrl': avatarUrl,
    'sellerVerified': sellerVerified,
  };

  AuthUser copyWith({String? fullName, bool? sellerVerified}) => AuthUser(
    email: email,
    fullName: fullName ?? this.fullName,
    role: role,
    avatarUrl: avatarUrl,
    sellerVerified: sellerVerified ?? this.sellerVerified,
  );

  /// The name, or the email when there is no name.
  String get displayName => fullName.trim().isEmpty ? email : fullName.trim();

  /// First letter of [displayName], for the avatar.
  String get initial => displayName.isEmpty
      ? '?'
      : String.fromCharCode(displayName.runes.first).toUpperCase();
}
