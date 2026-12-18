/// Countries Thriio delivers to (France first, per the SRS).
enum SupportedCountry {
  fr('FR', r'^\d{5}$'),
  be('BE', r'^\d{4}$'),
  lu('LU', r'^(L-?)?\d{4}$'),
  ch('CH', r'^\d{4}$'),
  mc('MC', r'^980\d{2}$');

  const SupportedCountry(this.isoCode, this._postalPattern);

  final String isoCode;
  final String _postalPattern;

  bool isValidPostalCode(String value) =>
      RegExp(_postalPattern, caseSensitive: false).hasMatch(value.trim());
}

class PostalAddress {
  const PostalAddress({
    this.streetNumber = '',
    required this.line1,
    this.line2,
    required this.postalCode,
    required this.city,
    required this.country,
  });

  /// House number, e.g. `12` or `12 bis`. Asked before the street.
  final String streetNumber;

  /// The street, without the house number.
  final String line1;
  final String? line2;
  final String postalCode;
  final String city;
  final SupportedCountry country;

  /// The body the API expects for an address.
  Map<String, Object?> toJson() => {
    'streetNumber': streetNumber,
    'line1': line1,
    'line2': line2,
    'postalCode': postalCode,
    'city': city,
    'country': country.isoCode,
  };
}

/// Everything needed to open a workshop (professional buyer) account.
///
/// One email = one Thriio account: the server rejects an email already used
/// by any customer, workshop or seller account.
class WorkshopRegistration {
  const WorkshopRegistration({
    required this.workshopName,
    required this.companyNumber,
    required this.vatNumber,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.billingAddress,
    required this.deliveryAddress,
    required this.acceptedTerms,
    required this.verificationToken,
    required this.authorizedIdToken,
  });

  final String workshopName;

  /// SIRET in France, the national company number elsewhere.
  final String companyNumber;
  final String vatNumber;

  final String fullName;
  final String email;
  final String phone;

  final PostalAddress billingAddress;
  final PostalAddress deliveryAddress;

  final bool acceptedTerms;

  /// Proof the email is verified: the onboarding token from
  /// `verifyRegistrationCode`, or the Google / Apple ID token.
  final String verificationToken;

  /// From `uploadRegistrationAuthorizedId`: the authorized person's ID,
  /// required.
  final String authorizedIdToken;
}

/// The authorized person's ID uploaded during the workshop registration,
/// before the account exists.
class UploadedAuthorizedId {
  const UploadedAuthorizedId({required this.token, required this.document});

  /// Sent with "Create Account" ([WorkshopRegistration.authorizedIdToken]).
  final String token;
  final AuthorizedIdDocument document;
}

/// A workshop's authorized-person ID (the file itself stays on the server).
class AuthorizedIdDocument {
  const AuthorizedIdDocument({
    required this.fileName,
    required this.contentType,
    required this.size,
    this.status = 'PENDING',
  });

  factory AuthorizedIdDocument.fromJson(Map<String, dynamic> json) =>
      AuthorizedIdDocument(
        fileName: json['fileName'] as String,
        contentType: json['contentType'] as String,
        size: (json['size'] as num?)?.toInt() ?? 0,
        status: (json['status'] as String?) ?? 'PENDING',
      );

  final String fileName;
  final String contentType;
  final int size;

  /// PENDING, APPROVED or REJECTED.
  final String status;

  bool get isPdf => contentType == 'application/pdf';
}

/// Name and verified email returned by Google or Apple.
class SocialProfile {
  const SocialProfile({
    required this.fullName,
    required this.email,
    required this.idToken,
  });

  final String fullName;
  final String email;
  final String idToken;
}

/// What the server found once the email code was verified.
enum RegistrationEmailStatus {
  /// New email: continue the registration.
  available,

  /// An unfinished registration exists: continue it (the server keeps the
  /// draft for the onboarding token).
  resumable,

  /// The email already has an account (customer, workshop or seller). The
  /// server opens a session for it, so the user can be logged in directly.
  accountExists,
}

/// Result of verifying the registration code.
///
/// Account roles are only revealed after the email is proven.
class RegistrationEmailCheck {
  const RegistrationEmailCheck({required this.status, this.onboardingToken});

  final RegistrationEmailStatus status;

  /// Short-lived token for the rest of the sign-up; null for
  /// [RegistrationEmailStatus.accountExists].
  final String? onboardingToken;
}
