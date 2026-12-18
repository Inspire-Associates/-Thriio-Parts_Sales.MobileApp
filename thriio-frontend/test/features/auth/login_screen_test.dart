import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:thriio/app/router/app_routes.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/common/auth/data/repositories/fake_auth_repository.dart';
import 'package:thriio/features/common/auth/domain/repositories/auth_repository.dart';
import 'package:thriio/features/common/auth/presentation/providers/auth_repository_provider.dart';
import 'package:thriio/features/common/auth/presentation/screens/forgot_password_screen.dart';
import 'package:thriio/features/common/auth/presentation/screens/login_screen.dart';
import 'package:thriio/features/common/auth/presentation/screens/reset_password_screen.dart';
import 'package:thriio/features/common/auth/presentation/screens/set_password_screen.dart';
import 'package:thriio/features/common/auth/presentation/widgets/email_code_field.dart';
import 'package:thriio/features/common/auth/presentation/widgets/password_widgets.dart';
import 'package:thriio/l10n/app_localizations.dart';

class _UnregisteredRepository extends FakeAuthRepository {
  _UnregisteredRepository() : super(delay: Duration.zero);

  @override
  Future<LoginMethod> startLogin(String email) async =>
      throw const AuthFailure(AuthFailureReason.accountNotFound);
}

/// An account that created a password in Manage profile.
FakeAuthRepository _withPassword() =>
    FakeAuthRepository(delay: Duration.zero)
      ..passwords['garage@example.fr'] = 'Garage#2026';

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

/// Home with an "Open login" button, the login screen and Forgot password.
Widget _routerApp(WidgetTester tester, FakeAuthRepository repository) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: TextButton(
            onPressed: () => context.push('/login'),
            child: const Text('Open login'),
          ),
        ),
      ),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, state) =>
            ForgotPasswordScreen(initialEmail: state.extra as String?),
      ),
    ],
  );
  addTearDown(router.dispose);

  return ProviderScope(
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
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
  testWidgets('Login starts with the email only, no create-account link', (
    tester,
  ) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_buildLogin());
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Apple'), findsOneWidget);

    // The password is asked after Continue, only if the account has one.
    expect(find.text('Password'), findsNothing);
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

    // Wrong code auto-submits on the fourth digit.
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), '0000');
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
    // No password on this account: the message suggests adding one.
    expect(find.text('Add a password to log in faster'), findsOneWidget);

    await tester.tap(find.text('Add password'));
    await tester.pumpAndSettle();
    expect(find.byType(SetPasswordScreen), findsOneWidget);
  });

  testWidgets('Logged in with a password: no reminder', (tester) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_routerApp(tester, _withPassword()));
    await _tapText(tester, 'Open login');

    await tester.enterText(find.byType(TextFormField), 'garage@example.fr');
    await _tapText(tester, 'Continue');
    await tester.enterText(find.byType(TextFormField), 'Garage#2026');
    await _tapText(tester, 'Log In');

    expect(find.text("You're logged in."), findsOneWidget);
    expect(find.text('Add password'), findsNothing);
  });

  testWidgets('Account with a password: Continue asks for it', (tester) async {
    await _setPhoneSize(tester);
    final repository = _withPassword();
    await tester.pumpWidget(_routerApp(tester, repository));
    await _tapText(tester, 'Open login');

    await tester.enterText(find.byType(TextFormField), 'garage@example.fr');
    await _tapText(tester, 'Continue');

    expect(find.text('Enter your password'), findsWidgets);
    expect(find.text('Verify Your Email'), findsNothing);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Email me a code instead'), findsOneWidget);

    // Wrong password: an error, still signed out.
    await tester.enterText(find.byType(TextFormField), 'Wrong#2026');
    await _tapText(tester, 'Log In');
    expect(find.textContaining('Wrong password'), findsOneWidget);
    expect(repository.currentUser.value, isNull);

    // Shown with the eye, then logged in.
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Garage#2026');
    await _tapText(tester, 'Log In');
    expect(repository.currentUser.value?.email, 'garage@example.fr');
    expect(find.text('Open login'), findsOneWidget);
  });

  testWidgets('Password step: "Email me a code instead" opens the code step', (
    tester,
  ) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_buildLogin(repository: _withPassword()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'garage@example.fr');
    await _tapText(tester, 'Continue');
    await _tapText(tester, 'Email me a code instead');

    expect(find.text('Verify Your Email'), findsOneWidget);
  });

  testWidgets('Forgot password: code, then new password on its own screen', (
    tester,
  ) async {
    await _setPhoneSize(tester, const Size(390, 1400));
    final repository = _withPassword();
    await tester.pumpWidget(_routerApp(tester, repository));

    await _tapText(tester, 'Open login');
    await tester.enterText(find.byType(TextFormField), 'garage@example.fr');
    await _tapText(tester, 'Continue');
    await _tapText(tester, 'Forgot password?');

    // The email comes along.
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('garage@example.fr'), findsOneWidget);
    await _tapText(tester, 'Send Reset Code');

    // Code step: no password fields until the code is verified.
    expect(find.text('Check your email'), findsOneWidget);
    expect(find.byType(PasswordStrengthPanel), findsNothing);
    await _tapText(tester, 'Verify Code');
    expect(find.text('Enter the 4-digit code'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '9999');
    await _tapText(tester, 'Verify Code');
    expect(find.text('Create New Password'), findsNothing);
    expect(repository.passwords['garage@example.fr'], isNot('Newpass#2027'));

    // The 4th digit verifies on its own.
    await tester.enterText(find.byType(TextField).first, '1234');
    await tester.pumpAndSettle();

    // The new password screen.
    expect(find.text('Create New Password'), findsOneWidget);
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
    final fields = find.descendant(
      of: find.byType(ResetPasswordScreen),
      matching: find.byType(TextFormField),
    );
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), 'weak');
    await tester.enterText(fields.at(1), 'weak');
    await _tapText(tester, 'Update Password');
    expect(find.text('Meet every rule below'), findsOneWidget);
    expect(
      find.text('Password Strength: Weak', findRichText: true),
      findsOneWidget,
    );

    await tester.enterText(fields.at(0), 'Newpass#2027');
    await tester.pump();
    expect(
      find.text('Password Strength: Strong', findRichText: true),
      findsOneWidget,
    );
    await tester.enterText(fields.at(1), 'Newpass#2028');
    await _tapText(tester, 'Update Password');
    expect(find.text("The passwords don't match"), findsOneWidget);

    await tester.enterText(fields.at(1), 'Newpass#2027');
    await _tapText(tester, 'Update Password');

    // Signed in, back where the user came from.
    expect(repository.passwords['garage@example.fr'], 'Newpass#2027');
    expect(repository.currentUser.value?.email, 'garage@example.fr');
    expect(find.text('Open login'), findsOneWidget);
    expect(find.text("Password reset. You're logged in."), findsOneWidget);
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

  testWidgets('Forgot password: no overflow on a small phone, both steps', (
    tester,
  ) async {
    await _setPhoneSize(tester, const Size(320, 640));
    for (final (locale, scale) in [
      (const Locale('fr'), 1.0),
      (const Locale('en'), 1.5),
    ]) {
      await tester.pumpWidget(
        ProviderScope(
          // A new screen for each round.
          key: ValueKey(scale),
          overrides: [
            authRepositoryProvider.overrideWithValue(_withPassword()),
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
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: const ForgotPasswordScreen(initialEmail: 'garage@example.fr'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final send = find.byIcon(Icons.send_rounded).last;
      await tester.ensureVisible(send);
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(find.byType(EmailCodeField), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Typing the 4th digit verifies and opens the password screen.
      await tester.enterText(find.byType(TextField).first, '1234');
      await tester.pumpAndSettle();
      expect(find.byType(PasswordStrengthPanel), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
