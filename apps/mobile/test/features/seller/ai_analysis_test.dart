import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thriio/features/seller/ai_scan/presentation/screens/ai_analysis_screen.dart';
import 'package:thriio/l10n/app_localizations.dart';

Widget _app(
  Widget home, {
  Locale locale = const Locale('en'),
  double textScale = 1,
}) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: child!,
  ),
  home: home,
);

const _mockup = AiAnalysisScreen(
  logo: SizedBox(width: 114, height: 36),
  progress: AiAnalysisProgress(
    value: 0.68,
    step: AiAnalysisStep.details,
    partName: 'Headlight',
  ),
  cartCount: 3,
  hasNotifications: true,
);

void main() {
  testWidgets('shows the progress, with the steps before it done', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(_mockup));

    expect(find.textContaining('68%', findRichText: true), findsOneWidget);
    expect(find.text('Identifying the part (Headlight)'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(3));
    expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  for (final size in const [
    Size(320, 568),
    Size(360, 740),
    Size(844, 390),
    Size(820, 1180),
  ]) {
    for (final language in ['en', 'fr']) {
      testWidgets('fits $size in $language with large text', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _app(_mockup, locale: Locale(language), textScale: 1.6),
        );
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the simulation runs once, then finishes', (tester) async {
    var done = 0;
    await tester.pumpWidget(
      _app(SimulatedAiAnalysis(logo: const SizedBox(), onDone: (_) => done++)),
    );
    await tester.pump(const Duration(seconds: 4));
    expect(done, 0);
    await tester.pump(const Duration(seconds: 5));
    expect(find.textContaining('100%', findRichText: true), findsOneWidget);
    expect(done, 1);
  });

  testWidgets('leaving early never finishes it', (tester) async {
    var done = 0;
    await tester.pumpWidget(
      _app(SimulatedAiAnalysis(logo: const SizedBox(), onDone: (_) => done++)),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
    expect(done, 0);
  });
}
