import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thriio/core/storage/device_store.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/buyer/vehicle_selection/application/my_vehicles_controller.dart';
import 'package:thriio/features/buyer/vehicle_selection/data/vehicle_data.dart';
import 'package:thriio/features/buyer/vehicle_selection/presentation/screens/saved_vehicles_screen.dart';
import 'package:thriio/features/buyer/vehicle_selection/presentation/screens/vehicle_selection_screen.dart';
import 'package:thriio/features/marketplace/home/presentation/widgets/home_action_cards.dart';
import 'package:thriio/l10n/app_localizations.dart';

final _corolla = VehicleCatalog.samples.first;

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  Widget home = const VehicleSelectionScreen(),
  MemoryDeviceStore? store,
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        deviceStoreProvider.overrideWithValue(store ?? MemoryDeviceStore()),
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
        home: home,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return ProviderScope.containerOf(tester.element(find.byWidget(home)));
}

void _phone(WidgetTester tester, [Size size = const Size(390, 844)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _choose(WidgetTester tester, String field, String option) async {
  final dropdown = find.ancestor(
    of: find.text(field),
    matching: find.byType(DropdownButtonFormField<String>),
  );
  await tester.ensureVisible(dropdown);
  await tester.tap(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

void main() {
  test('Every vehicle picture exists', () {
    for (final name in {
      'vehicle_hero',
      for (final vehicle in VehicleCatalog.samples) ...[
        ?vehicle.image,
        ?vehicle.largeImage,
      ],
    }) {
      expect(
        File(VehicleCatalog.asset(name)).existsSync(),
        isTrue,
        reason: name,
      );
    }
  });

  testWidgets('Fields open one after the other; Find saves the vehicle', (
    tester,
  ) async {
    _phone(tester);
    final store = MemoryDeviceStore();
    final container = await _pump(tester, store: store);

    expect(find.text('Vehicle Selection'), findsOneWidget);
    // Nothing below Make can be chosen yet, nor searched.
    expect(find.text('Choose the one above first'), findsNWidgets(4));
    final find_ = find.widgetWithText(FilledButton, 'Find Compatible Parts');
    expect(tester.widget<FilledButton>(find_).onPressed, isNull);

    await _choose(tester, 'Make (Brand)', 'Toyota');
    // Only one Toyota model: chosen for them.
    expect(find.text('Corolla'), findsOneWidget);
    expect(find.text('Choose the one above first'), findsNWidgets(2));

    await _choose(tester, 'Year', '2018');
    // One engine and one variant for that year: filled in.
    expect(find.text('1.8L (2ZR-FE) Petrol'), findsOneWidget);
    expect(find.text('GLi'), findsOneWidget);
    expect(find.text('Selected Vehicle'), findsOneWidget);
    expect(
      find.text('Toyota Corolla GLi • 2018 • 1.8L Petrol'),
      findsOneWidget,
    );

    // Changing the make clears everything below.
    await _choose(tester, 'Make (Brand)', 'Honda');
    expect(find.text('Corolla'), findsNothing);
    expect(find.text('Toyota Corolla GLi • 2018 • 1.8L Petrol'), findsNothing);
    expect(
      find.text('Honda Vezel Hybrid • 2020 • 1.5L Hybrid'),
      findsOneWidget,
    );

    await tester.ensureVisible(find_);
    await tester.tap(find_);
    await tester.pumpAndSettle();

    final vehicles = container.read(myVehiclesProvider);
    expect(vehicles.selected?.name, 'Honda Vezel');
    expect(vehicles.saved, hasLength(1));
    expect(store.values[MyVehiclesController.storageKey], isNotNull);
  });

  testWidgets('Saved vehicles: listed, the main one ticked, tap fills', (
    tester,
  ) async {
    _phone(tester);
    final vezel = VehicleCatalog.samples[2];

    // Saved earlier, loaded before the screen opens with the Corolla chosen.
    final store = MemoryDeviceStore({
      MyVehiclesController.storageKey: {
        'saved': [_corolla.id, vezel.id],
        'selected': _corolla.id,
      },
    });
    final container = ProviderContainer(
      overrides: [deviceStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    container.read(myVehiclesProvider);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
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
          home: const VehicleSelectionScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Toyota Corolla GLi • 2018 • 1.8L Petrol'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Honda Vezel'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Honda Vezel'), findsOneWidget);
    expect(find.text('2018 • 1.8L • GLi'), findsOneWidget);

    await tester.ensureVisible(find.text('Honda Vezel'));
    await tester.tap(find.text('Honda Vezel'));
    await tester.pumpAndSettle();
    expect(
      find.text('Honda Vezel Hybrid • 2020 • 1.5L Hybrid'),
      findsOneWidget,
    );

    // Manage Vehicles: remove the main one, the next becomes main.
    await tester.ensureVisible(find.text('Manage Vehicles'));
    await tester.tap(find.text('Manage Vehicles'));
    await tester.pumpAndSettle();
    expect(find.byType(SavedVehiclesScreen), findsOneWidget);
    expect(find.text('Main vehicle'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove vehicle').first);
    await tester.pumpAndSettle();
    expect(container.read(myVehiclesProvider).selected?.name, 'Honda Vezel');
  });

  testWidgets('No saved vehicles: Manage shows the empty page', (tester) async {
    _phone(tester);
    await _pump(tester, home: const SavedVehiclesScreen(title: 'My vehicles'));
    expect(
      find.text(
        'No saved vehicles yet. Saved vehicles make it faster to find parts that fit.',
      ),
      findsOneWidget,
    );
    expect(find.text('Add a vehicle'), findsOneWidget);
  });

  testWidgets('Home card shows the chosen vehicle', (tester) async {
    _phone(tester);
    final card = SelectVehicleCard(onTap: () {});
    final container = await _pump(tester, home: Scaffold(body: card));
    expect(find.text('Select Your Vehicle'), findsOneWidget);

    container.read(myVehiclesProvider.notifier).select(_corolla);
    await tester.pump();
    expect(find.text('Toyota Corolla GLi'), findsOneWidget);
    expect(find.text('2018 • 1.8L (2ZR-FE) Petrol'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);
  });

  for (final (size, scale, locale) in [
    (const Size(320, 640), 1.5, const Locale('fr')),
    (const Size(390, 844), 2.0, const Locale('en')),
  ]) {
    testWidgets('No overflow: ${size.width}px, text x$scale, $locale', (
      tester,
    ) async {
      _phone(tester, size);
      final container = await _pump(tester, locale: locale, textScale: scale);
      container.read(myVehiclesProvider.notifier)
        ..select(VehicleCatalog.samples[3])
        ..select(VehicleCatalog.samples[2])
        ..select(_corolla);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
