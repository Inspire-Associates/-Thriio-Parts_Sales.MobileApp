import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:thriio/app/router/app_routes.dart';
import 'package:thriio/features/common/account/application/profile_change_watcher.dart';
import 'package:thriio/features/common/account/presentation/screens/details/edit_profile_screen.dart';
import 'package:thriio/features/common/account/presentation/widgets/profile_change_notice.dart';
import 'package:thriio/features/common/auth/data/repositories/fake_auth_repository.dart';
import 'package:thriio/features/common/auth/domain/entities/account_details.dart';
import 'package:thriio/features/common/auth/domain/entities/auth_user.dart';
import 'package:thriio/features/common/auth/domain/repositories/auth_repository.dart';
import 'package:thriio/features/common/auth/presentation/providers/auth_repository_provider.dart';
import 'package:thriio/l10n/app_localizations.dart';

/// A seller whose changes wait for an admin; the test plays the admin.
class _Seller extends FakeAuthRepository {
  _Seller({String role = 'SELLER'}) : super(delay: Duration.zero) {
    _current.value = AuthUser(
      email: 'claire@example.fr',
      fullName: 'Claire Martin',
      role: role,
    );
  }

  final ValueNotifier<AuthUser?> _current = ValueNotifier(null);
  String name = 'Claire Martin';
  ({String fullName, String? phone})? pending;
  ProfileChangeDecision? decision;
  bool offline = false;
  int fetches = 0;
  final List<String> seen = [];

  @override
  ValueListenable<AuthUser?> get currentUser => _current;

  @override
  Future<AccountDetails> fetchAccount() async {
    fetches++;
    if (offline) throw const AuthFailure(AuthFailureReason.network);
    return AccountDetails(
      email: 'claire@example.fr',
      fullName: name,
      phone: '+33612345678',
      pendingChange: pending,
      changeDecision: decision,
    );
  }

  @override
  Future<bool> updateProfile({required String fullName, String? phone}) async {
    pending = (fullName: fullName, phone: phone);
    return false;
  }

  @override
  Future<void> markDecisionSeen(String id) async {
    seen.add(id);
    decision = null;
  }

  void decide({
    bool approved = true,
    bool name = true,
    bool phone = false,
    String? reason,
  }) {
    pending = null;
    if (approved && name) this.name = 'Claire Dupont';
    decision = ProfileChangeDecision(
      id: 'req-1',
      approved: approved,
      nameChanged: name,
      phoneChanged: phone,
      fullName: 'Claire Dupont',
      phone: '+33699999999',
      reason: reason,
    );
  }
}

Future<GoRouter> _pump(
  WidgetTester tester,
  _Seller seller, {
  Locale locale = const Locale('en'),
  String initialLocation = '/page',
}) async {
  Widget page(String label) => Scaffold(body: Text(label));
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => page('Splash')),
      GoRoute(path: '/page', builder: (_, _) => page('Any page')),
      GoRoute(path: '/edit', builder: (_, _) => const EditProfileScreen()),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(seller)],
      child: MaterialApp.router(
        locale: locale,
        routerConfig: router,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (_, child) =>
            ProfileChangeNotice(router: router, child: child!),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

/// Unmounts, so no timer is left running.
Future<void> _close(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox.shrink());

void main() {
  testWidgets('a decision made while the app was closed shows once', (
    tester,
  ) async {
    final seller = _Seller()..decide();
    await _pump(tester, seller);

    expect(find.text('Your name is updated'), findsOneWidget);
    expect(find.textContaining('New name: Claire Dupont'), findsOneWidget);
    expect(find.textContaining('New phone'), findsNothing);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(seller.seen, ['req-1']);

    // Nothing is waiting: no more requests.
    final fetches = seller.fetches;
    await tester.pump(ProfileChangeWatcher.interval * 3);
    expect(seller.fetches, fetches);
  });

  testWidgets('after Save changes, the answer shows without reopening', (
    tester,
  ) async {
    final seller = _Seller();
    await _pump(tester, seller, initialLocation: '/edit');

    await tester.enterText(find.byType(TextFormField).first, 'Claire Dupont');
    // The page can't close here (it is the first one), so call save's effect.
    seller.pending = (fullName: 'Claire Dupont', phone: '+33612345678');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(EditProfileScreen)),
    );
    await container.read(profileChangeWatcherProvider.notifier).check();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);

    seller.decide();
    await tester.pump(ProfileChangeWatcher.interval);
    await tester.pumpAndSettle();
    expect(find.text('Your name is updated'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('a refusal gives the reason, in French', (tester) async {
    final seller = _Seller()
      ..decide(
        approved: false,
        name: false,
        phone: true,
        reason: 'Numéro injoignable',
      );
    await _pump(tester, seller, locale: const Locale('fr'));

    expect(
      find.text('Votre numéro de téléphone n’a pas été modifié'),
      findsOneWidget,
    );
    expect(find.textContaining('Motif : Numéro injoignable'), findsOneWidget);
    expect(find.textContaining('+33699999999'), findsNothing);
  });

  testWidgets('waits for the splash screen to finish', (tester) async {
    final router = await _pump(
      tester,
      _Seller()..decide(name: true, phone: true),
      initialLocation: AppRoutes.splash,
    );
    expect(find.byType(AlertDialog), findsNothing);

    router.go('/page');
    await tester.pumpAndSettle();
    expect(find.text('Your name and phone number are updated'), findsOneWidget);
  });

  testWidgets('offline, it tries again', (tester) async {
    final seller = _Seller()
      ..decide()
      ..offline = true;
    await _pump(tester, seller);
    expect(find.byType(AlertDialog), findsNothing);

    seller.offline = false;
    await tester.pump(ProfileChangeWatcher.interval);
    await tester.pumpAndSettle();
    expect(find.text('Your name is updated'), findsOneWidget);
  });

  testWidgets('buyers are never checked', (tester) async {
    final buyer = _Seller(role: 'CUSTOMER')..decide();
    await _pump(tester, buyer);
    expect(buyer.fetches, 0);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
