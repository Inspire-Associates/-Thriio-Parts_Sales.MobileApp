import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thriio/core/storage/device_store.dart';
import 'package:thriio/core/theme/app_theme.dart';
import 'package:thriio/features/buyer/vehicle_selection/application/my_vehicles_controller.dart';
import 'package:thriio/features/buyer/vehicle_selection/data/vehicle_data.dart';
import 'package:thriio/features/buyer/vehicle_selection/presentation/screens/my_vehicles_screen.dart';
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

  testWidgets('Saved vehicles: listed, the main one ticked, tap edits', (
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

    // Tapping it loads it to edit, scrolled back up to the form.
    expect(find.text('Editing Honda Vezel Hybrid'), findsOneWidget);

    // Manage Vehicles: remove the main one, the next becomes main.
    await tester.scrollUntilVisible(
      find.text('Manage Vehicles'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Manage Vehicles'));
    await tester.pumpAndSettle();
    expect(find.byType(MyVehiclesScreen), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    // Remove the default one, after confirming.
    await tester.tap(find.byTooltip('Vehicle options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove vehicle'));
    await tester.pumpAndSettle();
    expect(find.text('Remove this saved vehicle?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Remove vehicle'));
    await tester.pumpAndSettle();
    expect(container.read(myVehiclesProvider).selected?.name, 'Honda Vezel');
  });

  testWidgets('Tapping a saved vehicle edits it in place', (tester) async {
    _phone(tester);
    final vezel = VehicleCatalog.samples[2];
    final container = await _pump(tester);
    container.read(myVehiclesProvider.notifier)
      ..select(vezel)
      ..select(_corolla);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Honda Vezel'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Honda Vezel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Honda Vezel'));
    await tester.pumpAndSettle();

    // The form shows the Vezel, in edit mode.
    expect(find.text('Editing Honda Vezel Hybrid'), findsOneWidget);
    final save = find.widgetWithText(OutlinedButton, 'Save changes');
    // Nothing changed yet.
    expect(tester.widget<OutlinedButton>(save).onPressed, isNull);

    await _choose(tester, 'Make (Brand)', 'Mitsubishi');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    final vehicles = container.read(myVehiclesProvider);
    // The Vezel became the L200, in the same place; the Corolla stays main.
    expect(vehicles.saved.map((v) => v.name), [
      'Toyota Corolla',
      'Mitsubishi L200',
    ]);
    expect(vehicles.selected?.name, 'Toyota Corolla');
    expect(find.text('Vehicle updated'), findsOneWidget);
    expect(find.text('Editing Honda Vezel Hybrid'), findsNothing);
  });

  testWidgets('Cancel editing keeps the saved vehicle', (tester) async {
    _phone(tester);
    final vezel = VehicleCatalog.samples[2];
    final container = await _pump(tester);
    container.read(myVehiclesProvider.notifier).select(vezel);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Honda Vezel'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Honda Vezel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Honda Vezel'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cancel editing'));
    await tester.pumpAndSettle();

    expect(find.text('Editing Honda Vezel Hybrid'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Save changes'), findsNothing);
    expect(container.read(myVehiclesProvider).saved, [vezel]);
  });

  testWidgets('My Vehicles: Edit in the menu opens the vehicle to edit', (
    tester,
  ) async {
    _phone(tester);
    final container = await _pump(tester, home: const MyVehiclesScreen());
    container.read(myVehiclesProvider.notifier).select(_corolla);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Vehicle options'));
    await tester.pumpAndSettle();
    // Already the default: no "Set as default".
    expect(find.text('Set as default'), findsNothing);
    await tester.tap(find.text('Edit vehicle'));
    await tester.pumpAndSettle();
    expect(find.byType(VehicleSelectionScreen), findsOneWidget);
    expect(find.text('Editing Toyota Corolla GLi'), findsOneWidget);

    await _choose(tester, 'Year', '2019');
    final save = find.widgetWithText(OutlinedButton, 'Save changes');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    // Back on My Vehicles with the edited vehicle.
    expect(find.byType(VehicleSelectionScreen), findsNothing);
    final vehicles = container.read(myVehiclesProvider);
    expect(vehicles.saved, hasLength(1));
    expect(vehicles.selected?.year, '2019');
  });

  test('replace keeps the place, drops a duplicate, keeps the main one', () {
    final container = ProviderContainer(
      overrides: [deviceStoreProvider.overrideWithValue(MemoryDeviceStore())],
    );
    addTearDown(container.dispose);
    final [corolla, corolla19, vezel, l200, ...] = VehicleCatalog.samples;
    final vehicles = container.read(myVehiclesProvider.notifier)
      ..select(l200)
      ..select(vezel)
      ..select(corolla);
    // [corolla (main), vezel, l200]: the Vezel becomes the L200.
    vehicles.replace(vezel.id, l200);
    expect(container.read(myVehiclesProvider).saved, [corolla, l200]);
    // Editing the main vehicle keeps it main.
    vehicles.replace(corolla.id, corolla19);
    expect(container.read(myVehiclesProvider).selected, corolla19);
  });

  testWidgets('No saved vehicles: My Vehicles shows the empty card', (
    tester,
  ) async {
    _phone(tester);
    await _pump(tester, home: const MyVehiclesScreen());
    expect(find.text('My Vehicles'), findsOneWidget);
    expect(
      find.text('No saved vehicles yet. Add a vehicle to get started.'),
      findsOneWidget,
    );
    expect(find.text('Add New Vehicle'), findsOneWidget);
    expect(find.text('Why add your vehicle?'), findsOneWidget);
  });

  testWidgets('My Vehicles: cards, default badge, set default, search', (
    tester,
  ) async {
    _phone(tester);
    final vezel = VehicleCatalog.samples[2];
    final container = await _pump(tester, home: const MyVehiclesScreen());
    container.read(myVehiclesProvider.notifier)
      ..select(vezel)
      ..select(_corolla);
    await tester.pumpAndSettle();

    expect(find.text('Toyota Corolla'), findsOneWidget);
    expect(find.text('Honda Vezel'), findsOneWidget);
    expect(find.text('1.8L (2ZR-FE) Petrol'), findsOneWidget);
    // Only the default one has the badge.
    expect(find.text('Default'), findsOneWidget);
    expect(find.text('Compatible Search'), findsNWidgets(2));

    // The Vezel's menu: make it the default.
    await tester.tap(find.byTooltip('Vehicle options').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set as default'));
    await tester.pumpAndSettle();
    expect(container.read(myVehiclesProvider).selected, vezel);

    // The default moves to the top; the Corolla is now second.
    expect(container.read(myVehiclesProvider).saved, [vezel, _corolla]);

    // Compatible Search on the Corolla makes it the default again.
    await tester.tap(find.text('Compatible Search').last);
    await tester.pumpAndSettle();
    expect(container.read(myVehiclesProvider).selected, _corolla);
  });

  for (final (size, scale, locale) in [
    (const Size(320, 640), 1.5, const Locale('fr')),
    (const Size(390, 844), 2.0, const Locale('en')),
  ]) {
    testWidgets('My Vehicles, no overflow: ${size.width}px x$scale $locale', (
      tester,
    ) async {
      _phone(tester, size);
      final container = await _pump(
        tester,
        home: const MyVehiclesScreen(),
        locale: locale,
        textScale: scale,
      );
      container.read(myVehiclesProvider.notifier)
        ..select(VehicleCatalog.samples[3])
        ..select(VehicleCatalog.samples[2])
        ..select(_corolla);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView).first, const Offset(0, -1200));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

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
