import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:thriio/app/router/app_routes.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/common/auth/data/repositories/fake_auth_repository.dart';
import 'package:thriio/features/common/auth/domain/entities/workshop_registration.dart';
import 'package:thriio/features/common/auth/presentation/providers/auth_repository_provider.dart';
import 'package:thriio/features/common/registration/data/postal_code_directory.dart';
import 'package:thriio/features/common/registration/presentation/providers/postal_code_provider.dart';
import 'package:thriio/features/seller/registration/data/seller_repository.dart';
import 'package:thriio/features/seller/registration/domain/seller_application.dart';
import 'package:thriio/features/seller/registration/presentation/providers/seller_providers.dart';
import 'package:thriio/features/seller/registration/presentation/screens/seller_business_details_screen.dart';
import 'package:thriio/features/seller/registration/presentation/screens/seller_status_screen.dart';
import 'package:thriio/features/seller/registration/presentation/screens/seller_verification_screen.dart';
import 'package:thriio/features/seller/registration/presentation/widgets/seller_ui.dart';
import 'package:thriio/l10n/app_localizations.dart';

const _details = SellerBusinessDetails(
  businessName: 'Lyon Auto Garage',
  businessType: SellerBusinessType.garage,
  contactName: 'Marie Martin',
  address: PostalAddress(
    streetNumber: '12',
    line1: 'Rue de la République',
    postalCode: '69002',
    city: 'Lyon',
    country: SupportedCountry.fr,
  ),
);

/// Small in-memory postal list instead of the CSV assets.
final _testPostalCodes = PostalCodeDirectory.fromCsv({
  SupportedCountry.fr:
      'country_code,postal_code,place_name\n'
      'FR,69001,Lyon\nFR,69002,Lyon',
});

Future<void> _settle(WidgetTester tester, [int steps = 4]) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<(FakeAuthRepository, FakeSellerRepository)> _pump(
  WidgetTester tester, {
  required String initialLocation,
  bool registered = false,
}) async {
  tester.view.physicalSize = const Size(430, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final auth = FakeAuthRepository(delay: Duration.zero);
  if (registered) {
    // The fake waits on a real timer, which the test clock never fires.
    await tester.runAsync(
      () => auth.registerSeller(
        details: _details,
        email: 'marie@garage.fr',
        verificationToken: 'token',
      ),
    );
  }
  final sellers = FakeSellerRepository(auth);

  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.sellerRegister,
        builder: (_, _) => const SellerBusinessDetailsScreen(),
      ),
      GoRoute(
        path: AppRoutes.sellerVerification,
        builder: (_, _) => const SellerVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.sellerStatus,
        builder: (_, _) => const SellerStatusScreen(),
      ),
      GoRoute(
        path: AppRoutes.buyerHome,
        builder: (_, _) => const Scaffold(body: Text('home')),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        sellerRepositoryProvider.overrideWithValue(sellers),
        postalCodeDirectoryProvider.overrideWith(
          (ref) async => _testPostalCodes,
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    ),
  );
  await _settle(tester, 2);
  return (auth, sellers);
}

Future<void> _uploadAll(FakeSellerRepository sellers) async {
  for (final type in SellerDocumentType.values) {
    await sellers.uploadDocument(
      type,
      Uint8List.fromList(List.filled(2048, 1)),
      fileName: '${type.slug}.pdf',
    );
  }
}

Future<void> _enter(WidgetTester tester, String label, String text) async {
  final field = find.byWidgetPredicate(
    (widget) => widget is SellerTextField && widget.label == label,
  );
  await tester.enterText(
    find.descendant(of: field, matching: find.byType(TextFormField)),
    text,
  );
}

void main() {
  testWidgets('Details -> email code -> seller account -> verification', (
    tester,
  ) async {
    final (auth, _) = await _pump(
      tester,
      initialLocation: AppRoutes.sellerRegister,
    );

    expect(find.text('Garage Registration'), findsOneWidget);

    await _enter(tester, 'Business Name', 'Lyon Auto Garage');
    await _enter(tester, 'Contact Person', 'Marie Martin');
    await _enter(tester, 'Business Email', 'marie@garage.fr');
    await _enter(tester, 'Business Phone', '+33 6 12 34 56 78');
    await _enter(tester, 'Street number', '12');
    await _enter(tester, 'Street Address', 'Rue de la République');
    await _enter(tester, 'City', 'Lyon');
    await _enter(tester, 'Postal Code', '69002');

    await tester.tap(find.text('Save & Continue'));
    await _settle(tester);

    await tester.enterText(
      find.byType(EditableText).last,
      FakeAuthRepository.testCode,
    );
    await _settle(tester);
    if (auth.currentUser.value == null) {
      await tester.tap(find.textContaining('Verify').last);
      await _settle(tester);
    }

    expect(auth.currentUser.value?.role, 'SELLER');
    expect(auth.registeredSeller?.details.businessName, 'Lyon Auto Garage');
    expect(find.text('Business Verification'), findsOneWidget);
    expect(find.text('Lyon Auto Garage'), findsOneWidget);
  });

  testWidgets('An already registered email is refused before any code', (
    tester,
  ) async {
    final (auth, _) = await _pump(
      tester,
      initialLocation: AppRoutes.sellerRegister,
    );

    await _enter(tester, 'Business Name', 'Lyon Auto Garage');
    await _enter(tester, 'Contact Person', 'Marie Martin');
    await _enter(tester, 'Business Email', FakeAuthRepository.takenEmail);
    await _enter(tester, 'Business Phone', '+33 6 12 34 56 78');
    await _enter(tester, 'Street number', '12');
    await _enter(tester, 'Street Address', 'Rue de la République');
    await _enter(tester, 'City', 'Lyon');
    await _enter(tester, 'Postal Code', '69002');

    await tester.tap(find.text('Save & Continue'));
    await _settle(tester);

    expect(
      find.text(
        'This email is already registered. Log in instead, or use a '
        'different email.',
      ),
      findsOneWidget,
    );
    expect(find.text('Garage Registration'), findsOneWidget);
    expect(auth.currentUser.value, isNull);
  });

  testWidgets('Required business fields are checked', (tester) async {
    final (auth, _) = await _pump(
      tester,
      initialLocation: AppRoutes.sellerRegister,
    );

    await tester.tap(find.text('Save & Continue'));
    await _settle(tester);

    expect(find.text('This field is required'), findsWidgets);
    expect(auth.currentUser.value, isNull);
  });

  testWidgets('Labels have no stars; the business phone is required', (
    tester,
  ) async {
    await _pump(tester, initialLocation: AppRoutes.sellerRegister);

    expect(
      find.text('Business Phone (optional)', findRichText: true),
      findsNothing,
    );
    await tester.tap(find.text('Save & Continue'));
    await _settle(tester);
    expect(find.text('Enter a phone number'), findsOneWidget);
    expect(
      find.text('Business Name (optional)', findRichText: true),
      findsNothing,
    );
    expect(find.textContaining('*', findRichText: true), findsNothing);
  });

  testWidgets('Submit needs the terms, a valid SIRET and all documents', (
    tester,
  ) async {
    final (_, sellers) = await _pump(
      tester,
      initialLocation: AppRoutes.sellerVerification,
      registered: true,
    );

    expect(find.text('Upload'), findsNWidgets(3));
    // No "not VAT registered" choice: the VAT number is always asked.
    expect(find.text('Tax Registration Status'), findsNothing);

    await _enter(tester, 'Business Registration Number', '1234');
    await _enter(tester, 'VAT Number', 'FR123');
    await tester.tap(find.text('Submit for Verification'));
    await _settle(tester, 2);
    expect(
      find.text('Enter a valid VAT number, e.g. FR44732829320'),
      findsOneWidget,
    );

    await _enter(tester, 'VAT Number', 'FR12345678901');
    await tester.tap(find.text('Submit for Verification'));
    await _settle(tester, 2);

    expect(find.text('Enter the 14-digit SIRET number.'), findsOneWidget);
    expect(find.text('Please confirm to continue.'), findsOneWidget);

    await _enter(tester, 'Business Registration Number', '123 456 789 00012');
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.text('Submit for Verification'));
    await _settle(tester, 2);

    expect(
      find.text('Upload all three documents before submitting.'),
      findsOneWidget,
    );
    expect((await sellers.fetchApplication()).status, SellerStatus.draft);
  });

  testWidgets('Submitting opens the status screen, under review', (
    tester,
  ) async {
    final (auth, sellers) = await _pump(
      tester,
      initialLocation: AppRoutes.buyerHome,
      registered: true,
    );
    await _uploadAll(sellers);

    GoRouter.of(tester.element(find.text('home')))
        .go(AppRoutes.sellerVerification);
    await _settle(tester, 2);

    expect(find.text('Uploaded'), findsNWidgets(3));

    await _enter(tester, 'Business Registration Number', '12345678900012');
    await _enter(tester, 'VAT Number', 'FR12345678901');
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.text('Submit for Verification'));
    await _settle(tester);

    final application = await sellers.fetchApplication();
    expect(application.status, SellerStatus.submitted);
    expect(application.registrationNumber, '12345678900012');
    expect(find.text('Verification Status'), findsOneWidget);
    expect(find.text('Your Application is Under Review'), findsOneWidget);
    expect(find.text('Pending'), findsNWidgets(3));
    expect(auth.currentUser.value?.role, 'SELLER');
  });
}
