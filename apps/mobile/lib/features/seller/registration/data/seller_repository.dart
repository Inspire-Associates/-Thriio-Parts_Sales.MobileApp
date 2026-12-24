import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';
import '../../../common/auth/data/repositories/fake_auth_repository.dart';
import '../../../common/auth/data/repositories/http_auth_repository.dart';
import '../../../common/auth/domain/entities/account_details.dart';
import '../../../common/auth/domain/repositories/auth_repository.dart';
import '../domain/seller_application.dart';

/// The signed-in seller's application: details, documents and review.
///
/// The account itself is created by [AuthRepository.registerSeller].
/// Failures are [AuthFailure]s, like the rest of the account screens.
abstract interface class SellerRepository {
  Future<SellerApplication> fetchApplication();

  /// "Edit Details" while the application is still a draft.
  Future<SellerApplication> updateDetails(SellerBusinessDetails details);

  /// A PDF, JPG or PNG under 10 MB. Replaces the previous file.
  Future<SellerApplication> uploadDocument(
    SellerDocumentType type,
    Uint8List bytes, {
    required String fileName,
  });

  Future<SellerApplication> removeDocument(SellerDocumentType type);

  /// A link that opens the document for 5 minutes, without logging in.
  Future<Uri> documentLink(SellerDocumentType type);

  Future<SellerApplication> submit(SellerVerificationSubmission submission);
}

class HttpSellerRepository implements SellerRepository {
  HttpSellerRepository(this._auth);

  final HttpAuthRepository _auth;

  Future<SellerApplication> _send(
    String method,
    String path, [
    Object? body,
  ]) async {
    final application = SellerApplication.fromJson(
      await _auth.authorized(method, path, body),
    );
    // Every seller screen reads the status here, so the session stays current.
    await _auth.setSellerVerified(application.status == SellerStatus.verified);
    return application;
  }

  @override
  Future<SellerApplication> fetchApplication() => _send('GET', '/sellers/me');

  @override
  Future<SellerApplication> updateDetails(SellerBusinessDetails details) =>
      _send('PATCH', '/sellers/me', details.toJson());

  @override
  Future<SellerApplication> uploadDocument(
    SellerDocumentType type,
    Uint8List bytes, {
    required String fileName,
  }) {
    return _send(
      'PUT',
      '/sellers/me/documents/${type.slug}',
      // Built per attempt: a FormData can only be sent once.
      () => FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: fileName),
      }),
    );
  }

  @override
  Future<SellerApplication> removeDocument(SellerDocumentType type) =>
      _send('DELETE', '/sellers/me/documents/${type.slug}');

  @override
  Future<Uri> documentLink(SellerDocumentType type) async {
    final data = await _auth.authorized(
      'POST',
      '/sellers/me/documents/${type.slug}/link',
    );
    return Uri.parse('${AppConfig.apiBaseUrl}${data['path']}');
  }

  @override
  Future<SellerApplication> submit(SellerVerificationSubmission submission) =>
      _send('POST', '/sellers/me/submit', submission.toJson());
}

/// Offline stand-in (no API_BASE_URL) and for tests. Keeps everything in
/// memory and starts from what [FakeAuthRepository.registerSeller] saved.
class FakeSellerRepository implements SellerRepository {
  FakeSellerRepository([this._auth]);

  final FakeAuthRepository? _auth;
  SellerApplication? _application;

  SellerApplication get _current {
    final existing = _application;
    if (existing != null) return existing;

    final seed = _auth?.registeredSeller;
    if (seed == null) throw const AuthFailure(AuthFailureReason.sessionExpired);

    return _application = SellerApplication(
      applicationId: 'SEL-${DateTime.now().year}-00001',
      status: SellerStatus.draft,
      businessName: seed.details.businessName,
      businessType: seed.details.businessType,
      contactName: seed.details.contactName,
      email: seed.email,
      phone: seed.details.phone,
      address: _address(seed.details),
    );
  }

  static AddressDetails _address(SellerBusinessDetails details) =>
      AddressDetails.fromPostal(details.address);

  SellerApplication _copy({
    SellerStatus? status,
    SellerBusinessDetails? details,
    List<SellerDocument>? documents,
    SellerVerificationSubmission? submission,
    DateTime? submittedAt,
  }) {
    final c = _current;
    return _application = SellerApplication(
      applicationId: c.applicationId,
      status: status ?? c.status,
      businessName: details?.businessName ?? c.businessName,
      businessType: details?.businessType ?? c.businessType,
      contactName: details?.contactName ?? c.contactName,
      email: c.email,
      phone: details == null ? c.phone : details.phone,
      address: details == null ? c.address : _address(details),
      registrationNumber:
          submission?.registrationNumber ?? c.registrationNumber,
      vatRegistered: submission?.vatRegistered ?? c.vatRegistered,
      vatNumber: submission == null ? c.vatNumber : submission.vatNumber,
      submittedAt: submittedAt ?? c.submittedAt,
      documents: documents ?? c.documents,
    );
  }

  void _checkEditable() {
    if (!_current.status.isEditable) {
      throw const AuthFailure(AuthFailureReason.applicationLocked);
    }
  }

  @override
  Future<SellerApplication> fetchApplication() async => _current;

  @override
  Future<SellerApplication> updateDetails(SellerBusinessDetails details) async {
    _checkEditable();
    return _copy(details: details);
  }

  @override
  Future<SellerApplication> uploadDocument(
    SellerDocumentType type,
    Uint8List bytes, {
    required String fileName,
  }) async {
    _checkEditable();
    final lower = fileName.toLowerCase();
    return _copy(
      documents: [
        ..._current.documents.where((d) => d.type != type),
        SellerDocument(
          type: type,
          fileName: fileName,
          contentType: lower.endsWith('.pdf')
              ? 'application/pdf'
              : lower.endsWith('.png')
              ? 'image/png'
              : 'image/jpeg',
          size: bytes.length,
        ),
      ],
    );
  }

  @override
  Future<SellerApplication> removeDocument(SellerDocumentType type) async {
    _checkEditable();
    return _copy(
      documents: _current.documents.where((d) => d.type != type).toList(),
    );
  }

  @override
  Future<Uri> documentLink(SellerDocumentType type) async =>
      throw const AuthFailure(AuthFailureReason.notAvailable);

  @override
  Future<SellerApplication> submit(
    SellerVerificationSubmission submission,
  ) async {
    _checkEditable();
    if (!_current.hasAllDocuments) {
      throw const AuthFailure(AuthFailureReason.documentsMissing);
    }
    return _copy(
      status: SellerStatus.submitted,
      submission: submission,
      submittedAt: DateTime.now(),
    );
  }
}
