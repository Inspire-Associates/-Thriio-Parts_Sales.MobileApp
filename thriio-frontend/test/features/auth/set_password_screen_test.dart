import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/common/auth/data/repositories/fake_auth_repository.dart';
import 'package:thriio/features/common/auth/presentation/providers/auth_repository_provider.dart';
import 'package:thriio/features/common/auth/presentation/screens/set_password_screen.dart';
import 'package:thriio/l10n/app_localizations.dart';

const _email = 'garage@example.fr';

Future<FakeAuthRepository> _pump(
  WidgetTester tester, {
  required bool hasPassword,
}) async {
  tester.view.physicalSize = const Size(400, 1500);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final repository = FakeAuthRepository(delay: Duration.zero);
  await tester.runAsync(
    () => repository.verifyEmailCode(
      email: _email,
      code: FakeAuthRepository.testCode,
    ),
  );
  if (hasPassword) repository.passwords[_email] = 'Garage#2026';

  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<bool>(
                  builder: (_) => SetPasswordScreen(
                    hasPassword: hasPassword,
                    email: _email,
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return repository;
}

Future<void> _tap(WidgetTester tester, String text) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Create password: the rules, then saved', (tester) async {
    final repository = await _pump(tester, hasPassword: false);

    expect(find.text('Create New Password'), findsOneWidget);
    expect(find.text('Current Password'), findsNothing);
    for (final rule in [
      '8+ characters',
      'Uppercase letter (A–Z)',
      'Lowercase letter (a–z)',
      'Number (0–9)',
      'Special character (!@#\$%^)',
    ]) {
      expect(find.text(rule), findsOneWidget);
    }

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Garage#2026');
    await tester.enterText(fields.at(1), 'Garage#2026');
    await _tap(tester, 'Update Password');

    expect(repository.passwords[_email], 'Garage#2026');
    expect(find.text('Open'), findsOneWidget);
    expect(
      find.text('Password created. You can now log in with it.'),
      findsOneWidget,
    );
  });

  testWidgets('Change password needs the current one', (tester) async {
    final repository = await _pump(tester, hasPassword: true);

    expect(find.text('Change Password'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Wrong#2026');
    await tester.enterText(fields.at(1), 'Newpass#2027');
    await tester.enterText(fields.at(2), 'Newpass#2027');
    await _tap(tester, 'Update Password');
    expect(find.text('Your current password is wrong.'), findsOneWidget);
    expect(repository.passwords[_email], 'Garage#2026');

    await tester.enterText(fields.at(0), 'Garage#2026');
    await _tap(tester, 'Update Password');
    expect(repository.passwords[_email], 'Newpass#2027');
    expect(find.text('Password updated'), findsOneWidget);
  });

  testWidgets('No overflow on a small phone with large text', (tester) async {
    await _pump(tester, hasPassword: true);
    tester.view.physicalSize = const Size(320, 640);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(1.5),
        ),
        child: tester.widget(find.byType(ProviderScope)),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
