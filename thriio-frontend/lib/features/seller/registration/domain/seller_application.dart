import '../../../common/auth/domain/entities/account_details.dart';
import '../../../common/auth/domain/entities/workshop_registration.dart';

/// What kind of business sells on Thriio.
enum SellerBusinessType {
  partsStore('PARTS_STORE'),
  garage('GARAGE'),
  dismantler('DISMANTLER'),
  other('OTHER');

  const SellerBusinessType(this.apiValue);

  final String apiValue;

  static SellerBusinessType fromApi(String? value) => values.firstWhere(
    (type) => type.apiValue == value,
    orElse: () => SellerBusinessType.other,
  );
}

/// Where the application is in the review.
enum SellerStatus {
  draft,
  submitted,
  underReview,
  verified,
  rejected;

  static SellerStatus fromApi(String? value) => switch (value) {
    'SUBMITTED' => submitted,
    'UNDER_REVIEW' => underReview,
    'VERIFIED' => verified,
    'REJECTED' => rejected,
    _ => draft,
  };

  /// Business details and documents can still change.
  bool get isEditable => this == draft || this == rejected;
}

/// The three documents every seller uploads.
enum SellerDocumentType {
  businessRegistration('BUSINESS_REGISTRATION', 'business-registration'),
  taxCertificate('TAX_CERTIFICATE', 'tax-certificate'),
  representativeId('REPRESENTATIVE_ID', 'representative-id');

  const SellerDocumentType(this.apiValue, this.slug);

  final String apiValue;

  /// Its part of the URL: `/sellers/me/documents/<slug>`.
  final String slug;

  static SellerDocumentType? fromApi(String? value) {
    for (final type in values) {
      if (type.apiValue == value) return type;
    }
    return null;
  }
}

enum DocumentReviewStatus {
  pending,
  approved,
  rejected;

  static DocumentReviewStatus fromApi(String? value) => switch (value) {
    'APPROVED' => approved,
    'REJECTED' => rejected,
    _ => pending,
  };
}

class SellerDocument {
  const SellerDocument({
    required this.type,
    required this.fileName,
    required this.contentType,
    required this.size,
    this.status = DocumentReviewStatus.pending,
  });

  final SellerDocumentType type;
  final String fileName;
  final String contentType;

  /// In bytes.
  final int size;
  final DocumentReviewStatus status;

  bool get isPdf => contentType == 'application/pdf';
}

/// Everything the three seller screens show.
class SellerApplication {
  const SellerApplication({
    required this.applicationId,
    required this.status,
    required this.businessName,
    required this.businessType,
    required this.contactName,
    required this.email,
    required this.address,
    this.phone,
    this.registrationNumber,
    this.vatRegistered,
    this.vatNumber,
    this.submittedAt,
    this.reviewStartedAt,
    this.verifiedAt,
    this.documents = const [],
  });

  factory SellerApplication.fromJson(Map<String, dynamic> json) {
    DateTime? date(String key) {
      final value = json[key];
      return value is String ? DateTime.tryParse(value)?.toLocal() : null;
    }

    final documents = <SellerDocument>[];
    for (final item in (json['documents'] as List<dynamic>? ?? const [])) {
      final map = item as Map<String, dynamic>;
      final type = SellerDocumentType.fromApi(map['type'] as String?);
      if (type == null) continue;
      documents.add(
        SellerDocument(
          type: type,
          fileName: map['fileName'] as String,
          contentType: map['contentType'] as String,
          size: (map['size'] as num).toInt(),
          status: DocumentReviewStatus.fromApi(map['status'] as String?),
        ),
      );
    }

    return SellerApplication(
      applicationId: json['applicationId'] as String,
      status: SellerStatus.fromApi(json['status'] as String?),
      businessName: json['businessName'] as String,
      businessType: SellerBusinessType.fromApi(json['businessType'] as String?),
      contactName: (json['contactName'] as String?) ?? '',
      email: json['email'] as String,
      phone: json['phone'] as String?,
      address: AddressDetails.fromJson(json['address'] as Map<String, dynamic>),
      registrationNumber: json['registrationNumber'] as String?,
      vatRegistered: json['vatRegistered'] as bool?,
      vatNumber: json['vatNumber'] as String?,
      submittedAt: date('submittedAt'),
      reviewStartedAt: date('reviewStartedAt'),
      verifiedAt: date('verifiedAt'),
      documents: documents,
    );
  }

  /// Shown as "Application ID", e.g. `SEL-2026-00148`.
  final String applicationId;
  final SellerStatus status;
  final String businessName;
  final SellerBusinessType businessType;
  final String contactName;
  final String email;
  final String? phone;
  final AddressDetails address;
  final String? registrationNumber;
  final bool? vatRegistered;
  final String? vatNumber;
  final DateTime? submittedAt;
  final DateTime? reviewStartedAt;
  final DateTime? verifiedAt;
  final List<SellerDocument> documents;

  SellerDocument? document(SellerDocumentType type) {
    for (final document in documents) {
      if (document.type == type) return document;
    }
    return null;
  }

  bool get hasAllDocuments =>
      SellerDocumentType.values.every((type) => document(type) != null);

  /// "No. 123, Hospital Road, Jaffna"
  String get shortAddress => '${address.street}, ${address.city}';
}

/// Screen 1 (Business Details), for a new seller or "Edit Details".
class SellerBusinessDetails {
  const SellerBusinessDetails({
    required this.businessName,
    required this.businessType,
    required this.contactName,
    required this.address,
    this.phone,
  });

  final String businessName;
  final SellerBusinessType businessType;
  final String contactName;
  final String? phone;
  final PostalAddress address;

  Map<String, Object?> toJson() => {
    'businessName': businessName,
    'businessType': businessType.apiValue,
    'fullName': contactName,
    'phone': phone,
    'address': address.toJson(),
  };
}

/// Screen 2 (Business Verification): "Submit for Verification".
class SellerVerificationSubmission {
  const SellerVerificationSubmission({
    required this.registrationNumber,
    required this.vatRegistered,
    required this.acceptedTerms,
    this.vatNumber,
  });

  final String registrationNumber;
  final bool vatRegistered;
  final String? vatNumber;
  final bool acceptedTerms;

  Map<String, Object?> toJson() => {
    'registrationNumber': registrationNumber,
    'vatRegistered': vatRegistered,
    if (vatRegistered) 'vatNumber': vatNumber,
    'acceptedTerms': acceptedTerms,
  };
}
