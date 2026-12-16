import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/common/auth/data/repositories/fake_auth_repository.dart';
import 'package:thriio/features/common/auth/domain/repositories/auth_repository.dart';
import 'package:thriio/features/common/auth/presentation/providers/auth_repository_provider.dart';
import 'package:thriio/features/common/auth/presentation/screens/login_screen.dart';
import 'package:thriio/l10n/app_localizations.dart';

class _UnregisteredRepository extends FakeAuthRepository {
  _UnregisteredRepository() : super(delay: Duration.zero);

  @override
  Future<void> requestEmailCode(
    String email, {
    EmailCodePurpose purpose = EmailCodePurpose.login,
  }) async => throw const AuthFailure(AuthFailureReason.accountNotFound);
}

Widget _buildLogin({
  Locale locale = const Locale('en'),
  double textScale = 1,
  FakeAuthRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(
        repository ?? FakeAuthRepository(delay: Duration.zero),
      ),
    ],
    child: MaterialApp(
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
      home: const LoginScreen(),
    ),
  );
}

Future<void> _setPhoneSize(
  WidgetTester tester, [
  Size size = const Size(390, 844),
]) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Login has email only: no password, no create-account link', (
    tester,
  ) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_buildLogin());
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Apple'), findsOneWidget);

    expect(find.textContaining('Password'), findsNothing);
    expect(find.textContaining('account?'), findsNothing);
  });

  testWidgets('Invalid email shows an error and stays on step 1', (
    tester,
  ) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_buildLogin());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'not-an-email');
    await _tapText(tester, 'Continue');

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Verify Your Email'), findsNothing);
  });

  testWidgets('Unregistered email shows a toast and no code step', (
    tester,
  ) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_buildLogin(repository: _UnregisteredRepository()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'nobody@example.fr');
    await _tapText(tester, 'Continue');

    expect(find.textContaining("This email isn't registered"), findsOneWidget);
    expect(find.text('Verify Your Email'), findsNothing);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.textContaining("This email isn't registered"), findsNothing);
  });

  testWidgets('Email -> code -> wrong code error -> back to email', (
    tester,
  ) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_buildLogin());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'garage@example.fr');
    await _tapText(tester, 'Continue');

    expect(find.text('Verify Your Email'), findsOneWidget);
    expect(find.text('garage@example.fr'), findsOneWidget);
    expect(find.text('(02:00)'), findsOneWidget);

    // Wrong code auto-submits on the sixth digit.
    await tester.enterText(find.byType(TextField), '000000');
    await tester.pumpAndSettle();
    expect(find.textContaining("That code isn't right"), findsOneWidget);

    // Resend unlocks after the countdown.
    await tester.pump(const Duration(seconds: 121));
    expect(find.textContaining('(0'), findsNothing);
    expect(find.text('Resend Code'), findsOneWidget);

    await _tapText(tester, 'Change Email Address');
    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('Correct code logs in and returns to the previous screen', (
    tester,
  ) async {
    await _setPhoneSize(tester);

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => context.push('/login'),
                child: const Text('Open login'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(delay: Duration.zero),
          ),
        ],
        child: MaterialApp.router(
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

    await _tapText(tester, 'Open login');
    await tester.enterText(find.byType(TextFormField), 'me@example.fr');
    await _tapText(tester, 'Continue');

    await tester.enterText(find.byType(TextField), FakeAuthRepository.testCode);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('Open login'), findsOneWidget);
    expect(find.text("You're logged in."), findsOneWidget);
  });

  testWidgets('Google shows coming soon for now', (tester) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_buildLogin());
    await tester.pumpAndSettle();

    await _tapText(tester, 'Google');
    expect(find.text('Google sign-in is coming soon.'), findsOneWidget);
  });

  testWidgets('No overflow: small phone in French and large text', (
    tester,
  ) async {
    await _setPhoneSize(tester, const Size(320, 640));
    await tester.pumpWidget(_buildLogin(locale: const Locale('fr')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_buildLogin(textScale: 1.5));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
