import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thriio/core/storage/device_store.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/buyer/cart/application/cart_controller.dart';
import 'package:thriio/features/buyer/cart/presentation/screens/cart_screen.dart';
import 'package:thriio/features/marketplace/parts/application/known_parts_controller.dart';
import 'package:thriio/l10n/app_localizations.dart';
import 'package:thriio/l10n/app_localizations_en.dart';
import 'package:thriio/shared/models/part_summary.dart';

const _part = PartSummary(
  id: 'l-1',
  name: 'Alternateur Toyota Corolla 1.8 Hybride',
  vehicle: 'Toyota Corolla',
  condition: PartCondition.used,
  priceInCents: 24900,
);

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  const home = CartScreen();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [deviceStoreProvider.overrideWithValue(MemoryDeviceStore())],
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
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byWidget(home)),
  );
  container.read(knownPartsProvider.notifier).remember(const [_part]);
  container.read(cartProvider.notifier).add(_part.id);
  await tester.pumpAndSettle();
  return container;
}

void main() {
  final l10n = AppLocalizationsEn();

  testWidgets('Removing asks first; Cancel keeps the part', (tester) async {
    final container = await _pump(tester);

    await tester.tap(find.byTooltip(l10n.cartRemove));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text(l10n.cartRemoveConfirm), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(_part.name),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(container.read(cartProvider), {'l-1': 1});
  });

  testWidgets('Confirming removes the part', (tester) async {
    final container = await _pump(tester);

    await tester.tap(find.byTooltip(l10n.cartRemove));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cartRemoveAction));
    await tester.pumpAndSettle();

    expect(container.read(cartProvider), isEmpty);
    expect(find.text(l10n.cartEmpty), findsOneWidget);
  });

  testWidgets('The question is in French too', (tester) async {
    await _pump(tester, locale: const Locale('fr'));
    await tester.tap(find.byTooltip('Retirer du panier'));
    await tester.pumpAndSettle();
    expect(
      find.text('Voulez-vous vraiment retirer cet article ?'),
      findsOneWidget,
    );
    expect(find.text('Retirer'), findsOneWidget);
  });
}
