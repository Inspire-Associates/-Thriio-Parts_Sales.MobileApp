import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/common/auth/data/repositories/fake_auth_repository.dart';
import 'package:thriio/features/common/auth/domain/entities/workshop_registration.dart';
import 'package:thriio/features/common/auth/presentation/providers/auth_repository_provider.dart';
import 'package:thriio/features/common/registration/data/postal_code_directory.dart';
import 'package:thriio/features/common/registration/presentation/providers/postal_code_provider.dart';
import 'package:thriio/features/common/registration/presentation/screens/workshop_register_screen.dart';
import 'package:thriio/features/common/registration/presentation/widgets/authorized_id_upload.dart';
import 'package:thriio/l10n/app_localizations.dart';

import '../../support/labeled_field.dart';

/// Small in-memory postal list instead of the CSV assets.
final _testPostalCodes = PostalCodeDirectory.fromCsv({
  SupportedCountry.fr:
      'country_code,postal_code,place_name\n'
      'FR,75001,Paris\nFR,75002,Paris\nFR,69001,Lyon',
});

ProviderScope _scope(Widget child) => ProviderScope(
  overrides: [
    authRepositoryProvider.overrideWithValue(
      FakeAuthRepository(delay: Duration.zero),
    ),
    postalCodeDirectoryProvider.overrideWith((ref) async => _testPostalCodes),
    documentPickerProvider.overrideWithValue(_FakePicker()),
  ],
  child: child,
);

Widget _buildScreen({
  Locale locale = const Locale('en'),
  double textScale = 1,
}) {
  return _scope(
    MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: const WorkshopRegisterScreen(),
    ),
  );
}

Future<void> _setSize(
  WidgetTester tester, [
  Size size = const Size(390, 844),
]) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The file picker, without the platform dialog.
class _FakePicker implements DocumentPicker {
  @override
  Future<PickedDocument?> pick({
    List<String> extensions = kDocumentExtensions,
    int maxBytes = kMaxDocumentBytes,
  }) async => PickedDocument(bytes: Uint8List(4), fileName: 'passport.pdf');
}

Finder _field(WidgetTester tester, String label) => labeledField(tester, label);

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final field = _field(tester, label);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  // A focused field keeps scrolling itself into view; drop focus first.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _completeStep1(
  WidgetTester tester, {
  String email = 'garage@example.fr',
}) async {
  await _enter(tester, 'Full name', 'Marie Dupont');
  await _enter(tester, 'Email address', email);
  await _enter(tester, 'Phone number', '+33 6 12 34 56 78');
  await _tap(tester, find.text('Next'));
}

/// Step 2: type the code (verifies on the 4th digit).
Future<void> _verify(WidgetTester tester, [String code = '1234']) async {
  await tester.enterText(find.byType(TextField), code);
  await tester.pumpAndSettle();
}

/// Hides the "Email verified" snackbar so it can't cover the buttons.
Future<void> _verifyAndDismiss(WidgetTester tester) async {
  await _verify(tester);
  tester
      .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
      .clearSnackBars();
  await tester.pumpAndSettle();
}

Future<void> _completeStep2(WidgetTester tester) async {
  await _enter(tester, 'Workshop name', 'Garage Dupont');
  await _enter(tester, 'SIRET number', '732 829 320 00074');
  await _enter(tester, 'VAT number', 'FR 44 732 829 320');
  await _tap(tester, find.byKey(const Key('authorized-id-upload')));
  await _tap(tester, find.text('Next'));
}

Future<void> _completeStep3(WidgetTester tester) async {
  await _enter(tester, 'Street number', '12');
  await _enter(tester, 'Street address', 'Rue de la Paix');
  await _enter(tester, 'Postal code', '75002');
  await _enter(tester, 'City', 'Paris');
  await _tap(
    tester,
    find.text('I agree to the Terms of Service and Privacy Policy'),
  );
  await _tap(tester, find.text('Create Account'));
}

void main() {
  testWidgets('Step 1: account fields, phone required, no extra texts', (
    tester,
  ) async {
    await _setSize(tester);
    await tester.pumpWidget(_buildScreen());
    await tester.pumpAndSettle();

    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(find.text('Your account'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.textContaining('(optional)'), findsNothing);
    expect(
      find.text("We'll email you a code to verify this address."),
      findsOneWidget,
    );

    // Removed texts.
    expect(find.textContaining('only one Thriio account'), findsNothing);
    expect(find.text('Who should we contact about orders?'), findsNothing);

    // Later steps are not on screen yet.
    expect(find.text('Workshop name'), findsNothing);
    expect(find.text('Street address'), findsNothing);
    expect(find.textContaining('Password'), findsNothing);
  });

  testWidgets('Next checks step 1, then asks for the email code', (
    tester,
  ) async {
    await _setSize(tester);
    await tester.pumpWidget(_buildScreen());
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Next'));

    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(find.text('This field is required'), findsOneWidget); // name
    expect(find.text('Enter your email address'), findsWidgets); // email

    // Phone is required, and must be a real number.
    expect(find.text('Enter a phone number'), findsOneWidget);
    await _enter(tester, 'Phone number', '12');
    await _tap(tester, find.text('Next'));
    expect(
      find.text('Enter a valid number (France, +33), e.g. 6 12 34 56 78'),
      findsOneWidget,
    );

    await _completeStep1(tester);

    // Email verified before any business details.
    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(find.text('Verify Your Email'), findsOneWidget);
    expect(find.text('garage@example.fr'), findsOneWidget);
    expect(find.text('Workshop name'), findsNothing);

    // Wrong code stays here.
    await _verify(tester, '0000');
    expect(find.text('Verify Your Email'), findsOneWidget);

    await _verify(tester);
    expect(find.text('Step 3 of 4'), findsOneWidget);
    expect(find.text('Workshop name'), findsOneWidget);
    expect(
      find.text('Email verified. Now tell us about your workshop.'),
      findsOneWidget,
    );
  });

  testWidgets('Invalid SIRET; Back keeps data and skips a second code', (
    tester,
  ) async {
    await _setSize(tester);
    await tester.pumpWidget(_buildScreen());
    await tester.pumpAndSettle();

    await _completeStep1(tester);
    await _verifyAndDismiss(tester);

    await _enter(tester, 'Workshop name', 'Garage Dupont');
    await _enter(tester, 'SIRET number', '123');
    await _tap(tester, find.text('Next'));
    expect(find.text('Enter the 14-digit SIRET number'), findsOneWidget);
    // The VAT number is required too, in a valid format.
    expect(find.text('Enter the VAT number'), findsOneWidget);
    // So is the authorized person's ID.
    expect(
      find.text('Upload the ID of the owner or an authorized person.'),
      findsOneWidget,
    );
    await _enter(tester, 'VAT number', 'FR123');
    await _tap(tester, find.text('Next'));
    expect(
      find.text('Enter a valid VAT number, e.g. FR44732829320'),
      findsOneWidget,
    );

    await _tap(tester, find.text('Back'));
    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(find.text('Marie Dupont'), findsOneWidget);

    // Same email: already verified, straight back to the workshop step.
    await _tap(tester, find.text('Next'));
    expect(find.text('Step 3 of 4'), findsOneWidget);
    expect(find.text('Garage Dupont'), findsOneWidget);

    // A changed email needs a new code.
    await _tap(tester, find.text('Back'));
    await _enter(tester, 'Email address', 'other@example.fr');
    await _tap(tester, find.text('Next'));
    expect(find.text('Verify Your Email'), findsOneWidget);
  });

  testWidgets('SIRET and VAT boxes on one line; ID upload shows the file', (
    tester,
  ) async {
    await _setSize(tester);
    await tester.pumpWidget(_buildScreen());
    await tester.pumpAndSettle();

    await _completeStep1(tester);
    await _verifyAndDismiss(tester);

    final siret = tester.getRect(_field(tester, 'SIRET number'));
    final vat = tester.getRect(_field(tester, 'VAT number'));
    expect(siret.top, closeTo(vat.top, 0.5));
    expect(siret.right, lessThan(vat.left));

    expect(
      find.textContaining('Authorized person ID', findRichText: true),
      findsOneWidget,
    );
    await _tap(tester, find.byKey(const Key('authorized-id-upload')));
    expect(find.text('passport.pdf'), findsOneWidget);
    expect(find.text('Replace'), findsOneWidget);
  });

  testWidgets('Step 4: postal code checked against the CSV list', (
    tester,
  ) async {
    await _setSize(tester);
    await tester.pumpWidget(_buildScreen());
    await tester.pumpAndSettle();

    await _completeStep1(tester);
    await _verifyAndDismiss(tester);
    await _completeStep2(tester);
    expect(find.text('Step 4 of 4'), findsOneWidget);

    expect(find.text('Street address'), findsOneWidget);
    await _tap(tester, find.text('Same as billing address'));
    expect(find.text('Street address'), findsNWidgets(2));
    await _tap(tester, find.text('Same as billing address'));

    // Bad format.
    await _enter(tester, 'Postal code', '7500');
    await _tap(tester, find.text('Create Account'));
    expect(find.text('Enter a valid postal code'), findsOneWidget);
    expect(find.text('Please accept the terms to continue'), findsOneWidget);

    // Right format, not in the list.
    await _enter(tester, 'Postal code', '99999');
    await _tap(tester, find.text('Create Account'));
    expect(
      find.text("This postal code doesn't exist in the selected country"),
      findsOneWidget,
    );

    // Listed code, but another city's.
    await _enter(tester, 'Postal code', '69001');
    await _enter(tester, 'City', 'Paris');
    await _tap(tester, find.text('Create Account'));
    expect(
      find.text("This postal code doesn't match the city"),
      findsOneWidget,
    );

    // The city's own code passes (case and accents don't matter).
    await _enter(tester, 'City', 'LYON');
    await _tap(tester, find.text('Create Account'));
    expect(find.text('Enter a valid postal code'), findsNothing);
    expect(
      find.text("This postal code doesn't exist in the selected country"),
      findsNothing,
    );
    expect(find.text("This postal code doesn't match the city"), findsNothing);

    // The street number comes before the street, and is required.
    final number = tester.getTopLeft(find.text('Street number').first);
    final street = tester.getTopLeft(find.text('Street address').first);
    expect(number.dx, lessThan(street.dx));
    expect(find.text('This field is required'), findsWidgets);
  });

  testWidgets('Typing the street suggests addresses; picking one fills them', (
    tester,
  ) async {
    await _setSize(tester, const Size(390, 1400));
    await tester.pumpWidget(_buildScreen());
    await tester.pumpAndSettle();

    await _completeStep1(tester);
    await _verifyAndDismiss(tester);
    await _completeStep2(tester);

    // Two characters: no suggestions, and no call.
    await _enter(tester, 'Street address', 'ru');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('75002 Paris'), findsNothing);

    await _enter(tester, 'Street address', 'rue de la paix');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    final suggestion = find.text('75002 Paris');
    expect(suggestion, findsOneWidget);
    await tester.tap(suggestion);
    await tester.pumpAndSettle();

    String text(String label) =>
        tester.widget<TextFormField>(_field(tester, label)).controller!.text;
    expect(text('Street number'), '12');
    expect(text('Street address'), 'Rue de la Paix');
    expect(text('Postal code'), '75002');
    expect(text('City'), 'Paris');
  });

  testWidgets('Country menu is as wide as the input field', (tester) async {
    await _setSize(tester);
    await tester.pumpWidget(_buildScreen());
    await tester.pumpAndSettle();

    await _completeStep1(tester);
    await _verifyAndDismiss(tester);

    final field = find.byType(DropdownButtonFormField<SupportedCountry>);
    final fieldWidth = tester.getSize(field).width;

    await _tap(tester, find.text('France'));

    final item = find.ancestor(
      of: find.text('Belgium').last,
      matching: find.byType(InkWell),
    );
    final itemWidth = tester.getSize(item.first).width;

    // Only the 1.3px outline is outside the menu.
    expect(itemWidth, closeTo(fieldWidth, 4));
  });

  testWidgets('Account -> code -> workshop -> addresses -> signed in', (
    tester,
  ) async {
    await _setSize(tester);

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => context.push('/register'),
                child: const Text('Open register'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const WorkshopRegisterScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _scope(
        MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );

    await _tap(tester, find.text('Open register'));
    await _completeStep1(tester);
    await _verifyAndDismiss(tester);
    await _completeStep2(tester);
    await _completeStep3(tester);

    // No second code and no second login.
    expect(find.text('Verify Your Email'), findsNothing);
    expect(find.byType(WorkshopRegisterScreen), findsNothing);
    expect(
      find.text("Workshop account created. Welcome to Thriio!"),
      findsOneWidget,
    );
  });

  testWidgets('An already registered email is refused before any code', (
    tester,
  ) async {
    await _setSize(tester);
    await tester.pumpWidget(_buildScreen());
    await tester.pumpAndSettle();

    await _completeStep1(tester, email: FakeAuthRepository.takenEmail);

    // No code is sent: the email step stays, with the message.
    expect(find.text('Verify Your Email'), findsNothing);
    expect(
      find.text(
        'This email is already registered. Log in instead, or use a '
        'different email.',
      ),
      findsOneWidget,
    );
    expect(find.text('Step 1 of 4'), findsOneWidget);
  });

  testWidgets('No overflow on any step: small phone in French, large text', (
    tester,
  ) async {
    await _setSize(tester, const Size(320, 640));
    await tester.pumpWidget(_buildScreen(locale: const Locale('fr')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_buildScreen(textScale: 1.5));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await _completeStep1(tester);
    expect(tester.takeException(), isNull);
    await _verifyAndDismiss(tester);
    expect(tester.takeException(), isNull);
    await _completeStep2(tester);
    expect(tester.takeException(), isNull);
  });
}
