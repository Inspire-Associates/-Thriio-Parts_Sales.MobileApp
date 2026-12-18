import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thriio/core/storage/device_store.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/buyer/cart/application/cart_controller.dart';
import 'package:thriio/features/buyer/saved_parts/application/saved_parts_controller.dart';
import 'package:thriio/features/buyer/saved_parts/presentation/screens/saved_parts_screen.dart';
import 'package:thriio/features/marketplace/home/data/home_sample_data.dart';
import 'package:thriio/l10n/app_localizations.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  List<String> saved = const [],
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        deviceStoreProvider.overrideWithValue(
          MemoryDeviceStore({
            if (saved.isNotEmpty) SavedPartsController.storageKey: saved,
          }),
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
        home: const SavedPartsScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();

  return ProviderScope.containerOf(
    tester.element(find.byType(SavedPartsScreen)),
  );
}

void main() {
  final parts = HomeSampleData.featuredParts;

  testWidgets('Nothing saved: the empty message', (tester) async {
    await _pump(tester);

    expect(find.text('Saved parts'), findsOneWidget);
    expect(
      find.text('No saved parts yet. Parts you save will appear here.'),
      findsOneWidget,
    );
  });

  testWidgets('Saved parts are listed; add to cart, then remove', (
    tester,
  ) async {
    final container = await _pump(tester, saved: [parts[1].id, parts[0].id]);

    expect(find.text(parts[0].name), findsOneWidget);
    expect(find.text(parts[1].name), findsOneWidget);
    // Newest first, as saved.
    expect(
      tester.getTopLeft(find.text(parts[1].name)).dy,
      lessThan(tester.getTopLeft(find.text(parts[0].name)).dy),
    );
    expect(
      find.text('Saved on this phone. They stay when you sign in.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Add to cart').first);
    await tester.pump();
    expect(container.read(cartProvider), {parts[1].id: 1});
    expect(find.text('In cart'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove from favourites').first);
    await tester.pump();
    expect(container.read(savedPartsProvider), [parts[0].id]);
    expect(find.text(parts[1].name), findsNothing);
  });

  testWidgets('No overflow: small phone, French, large text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(
      tester,
      saved: [for (final part in parts) part.id],
      locale: const Locale('fr'),
      textScale: 1.5,
    );

    expect(tester.takeException(), isNull);
  });
}
