import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thriio/features/common/account/presentation/widgets/editable_photo.dart';
import 'package:thriio/features/common/auth/data/repositories/fake_auth_repository.dart';
import 'package:thriio/features/common/auth/domain/entities/auth_user.dart';
import 'package:thriio/features/common/auth/domain/repositories/auth_repository.dart';
import 'package:thriio/features/common/auth/presentation/providers/auth_repository_provider.dart';
import 'package:thriio/features/common/registration/presentation/widgets/authorized_id_upload.dart';
import 'package:thriio/l10n/app_localizations.dart';

/// Records uploads instead of needing the server.
class _RecordingRepository extends FakeAuthRepository {
  _RecordingRepository() : super(delay: Duration.zero);

  final uploads = <(AccountImage, String)>[];

  @override
  Future<void> uploadImage(
    AccountImage kind,
    Uint8List bytes, {
    required String filename,
  }) async => uploads.add((kind, filename));
}

class _Picker implements DocumentPicker {
  _Picker(this.result);

  final Object result;
  List<String>? extensions;

  @override
  Future<PickedDocument?> pick({
    List<String> extensions = kDocumentExtensions,
    int maxBytes = kMaxDocumentBytes,
  }) async {
    this.extensions = extensions;
    final value = result;
    if (value is DocumentPickFailure) throw value;
    return value as PickedDocument;
  }
}

Future<void> _pump(
  WidgetTester tester,
  _RecordingRepository repository,
  _Picker picker,
  AccountImage kind,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        documentPickerProvider.overrideWithValue(picker),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: Scaffold(
          body: Center(
            child: EditablePhoto(
              kind: kind,
              user: const AuthUser(email: 'a@b.fr', fullName: 'Marie'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final kind in AccountImage.values) {
    testWidgets('${kind.name}: "Upload a file" sends the chosen image', (
      tester,
    ) async {
      final repository = _RecordingRepository();
      final picker = _Picker(
        PickedDocument(bytes: Uint8List(4), fileName: 'shop.png'),
      );
      await _pump(tester, repository, picker, kind);

      await tester.tap(find.byType(GestureDetector).first);
      await tester.pumpAndSettle();
      expect(find.text('Take a photo'), findsOneWidget);
      expect(find.text('Choose from gallery'), findsOneWidget);

      await tester.tap(find.text('Upload a file'));
      await tester.pumpAndSettle();

      expect(repository.uploads, [(kind, 'shop.png')]);
      expect(picker.extensions, ['jpg', 'jpeg', 'png', 'webp']);
      expect(find.text('Photo saved'), findsOneWidget);
    });
  }

  testWidgets('A file that is not an image is refused', (tester) async {
    final repository = _RecordingRepository();
    final picker = _Picker(
      const DocumentPickFailure(DocumentPickProblem.invalid),
    );
    await _pump(tester, repository, picker, AccountImage.avatar);

    await tester.tap(find.byType(GestureDetector).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upload a file'));
    await tester.pumpAndSettle();

    expect(repository.uploads, isEmpty);
    expect(
      find.text('Choose a JPG, PNG, WebP or HEIC photo under 8 MB.'),
      findsOneWidget,
    );
  });
}
