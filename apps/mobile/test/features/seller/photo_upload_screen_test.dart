import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
// ignore: depend_on_referenced_packages
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart'
    show
        ImagePickerOptions,
        ImagePickerPlatform,
        ImageSource,
        MultiImagePickerOptions;
import 'package:thriio/features/seller/ai_scan/presentation/screens/photo_upload_screen.dart';
import 'package:thriio/l10n/app_localizations.dart';

// A valid 1x1 PNG, so the photos can be decoded.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

PartPhoto _photo(int i) => PartPhoto(
  id: 'p$i',
  angle: PhotoAngle.values[i],
  file: XFile.fromData(Uint8List.fromList(_png), name: 'p$i.png'),
);

Future<void> _tapAndWait(WidgetTester tester, String label) async {
  await tester.runAsync(() async {
    await tester.tap(find.text(label));
    await Future<void>.delayed(const Duration(milliseconds: 400));
  });
  await tester.pump();
}

/// Hands back one photo, or [several], and remembers where it came from.
class _FakePicker extends ImagePickerPlatform {
  _FakePicker({this.several = 1});

  final int several;
  final sources = <ImageSource>[];

  @override
  Future<List<XFile>> getMultiImageWithOptions({
    MultiImagePickerOptions options = const MultiImagePickerOptions(),
  }) async {
    sources.add(ImageSource.gallery);
    return [
      for (var i = 0; i < several; i++)
        XFile.fromData(Uint8List.fromList(_png), name: 'new$i.png'),
    ];
  }

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    sources.add(source);
    return XFile.fromData(Uint8List.fromList(_png), name: 'new.png');
  }
}

/// The list builds its rows lazily: scrolls until the label is on screen.
Future<void> _scrollTo(WidgetTester tester, String label) async {
  for (var i = 0; i < 20 && find.text(label).evaluate().isEmpty; i++) {
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
  }
}

void main() {
  testWidgets('preview shows the five demo angles and the primary badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PhotoUploadScreen(logo: SizedBox(width: 110), preview: true),
      ),
    );
    await tester.pump();

    // The title and the stepper both say "Photo Upload".
    expect(find.text('Photo Upload'), findsWidgets);
    expect(find.text('Main'), findsOneWidget);
    expect(find.text('Close-up'), findsOneWidget);
    expect(find.text('Primary'), findsOneWidget);
    expect(find.text('Next Step'), findsOneWidget);
  });

  testWidgets('preview quality shows the highlighted problems', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PhotoUploadScreen(
          logo: SizedBox(width: 110),
          preview: true,
          previewQuality: true,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Image Quality Check'), findsOneWidget);
    expect(find.text('Blurry'), findsOneWidget);
    expect(find.text('Too Dark'), findsOneWidget);
    expect(find.text('Use Updated Images'), findsOneWidget);
    expect(find.text('Retake Selected'), findsOneWidget);
  });

  testWidgets('an incomplete quality answer never continues', (tester) async {
    var continued = false;
    await tester.pumpWidget(
      MaterialApp(
        home: PhotoUploadScreen(
          logo: const SizedBox(width: 110),
          initialPhotos: [_photo(0), _photo(1)],
          // Only one of the two photos is answered.
          onCheckQuality: (photos) async => [
            PhotoQualityResult(photos.first.id, const []),
          ],
          onContinue: (photos, primaryId) async => continued = true,
        ),
      ),
    );
    await tester.pump();

    await _tapAndWait(tester, 'Next Step');

    expect(continued, isFalse);
    expect(
      find.text('Quality check could not complete. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('all photos passing continues with the chosen primary', (
    tester,
  ) async {
    String? primary;
    var count = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: PhotoUploadScreen(
          logo: const SizedBox(width: 110),
          initialPhotos: [_photo(0), _photo(1)],
          initialPrimaryId: 'p1',
          onCheckQuality: (photos) async => [
            for (final p in photos) PhotoQualityResult(p.id, const []),
          ],
          onContinue: (photos, primaryId) async {
            count = photos.length;
            primary = primaryId;
          },
        ),
      ),
    );
    await tester.pump();

    await _tapAndWait(tester, 'Next Step');

    expect(count, 2);
    expect(primary, 'p1');
  });

  testWidgets('a photo with only warnings can be used anyway', (tester) async {
    List<PartPhoto>? used;
    await tester.pumpWidget(
      MaterialApp(
        home: PhotoUploadScreen(
          logo: const SizedBox(width: 110),
          initialPhotos: [_photo(0), _photo(1)],
          onCheckQuality: (photos) async => [
            PhotoQualityResult(photos[0].id, const []),
            PhotoQualityResult(photos[1].id, const [PhotoIssue.blurry]),
          ],
          onContinue: (photos, primaryId) async => used = photos,
        ),
      ),
    );
    await tester.pump();

    await _tapAndWait(tester, 'Next Step');
    expect(used, isNull);
    await _scrollTo(tester, 'Use these photos anyway');
    expect(find.text('Use these photos anyway'), findsOneWidget);

    await _tapAndWait(tester, 'Use these photos anyway');
    expect(used, hasLength(2));
  });

  for (final (label, source) in [
    ('Choose from gallery', ImageSource.gallery),
    ('Take a photo', ImageSource.camera),
  ]) {
    testWidgets('a photo with a warning is replaced: $label', (tester) async {
      final before = ImagePickerPlatform.instance;
      final picker = _FakePicker();
      ImagePickerPlatform.instance = picker;
      addTearDown(() => ImagePickerPlatform.instance = before);
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      List<PartPhoto>? used;
      final photos = [_photo(0), _photo(1), _photo(2)];
      await tester.pumpWidget(
        MaterialApp(
          home: PhotoUploadScreen(
            logo: const SizedBox(width: 110),
            initialPhotos: photos,
            initialResults: {
              'p0': [],
              'p1': [PhotoIssue.lowResolution],
              'p2': [PhotoIssue.lowResolution],
            },
            onCheckQuality: (photos) async => [
              for (final p in photos) PhotoQualityResult(p.id, const []),
            ],
            onContinue: (photos, primaryId) async => used = photos,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('Replace photo').first);
      await tester.pumpAndSettle();
      expect(picker.sources, isEmpty);
      await _tapAndWait(tester, label);
      await tester.pumpAndSettle();
      expect(picker.sources, [source]);
      // Its old warning is gone; the other photo keeps its own.
      expect(find.text('Image 2 – Low resolution'), findsNothing);
      expect(find.text('Image 3 – Low resolution'), findsOneWidget);

      await _tapAndWait(tester, 'Use Updated Images');
      expect(used?.map((p) => (p.id, p.angle)), [
        for (final p in photos) (p.id, p.angle),
      ]);
      expect(used?[1].file, isNot(same(photos[1].file)));
      expect(used?[2].file, same(photos[2].file));
    });
  }

  testWidgets('an unreadable photo cannot be used anyway', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PhotoUploadScreen(
          logo: const SizedBox(width: 110),
          initialPhotos: [_photo(0)],
          onCheckQuality: (photos) async => [
            PhotoQualityResult(photos[0].id, const [PhotoIssue.other]),
          ],
          onContinue: (photos, primaryId) async {},
        ),
      ),
    );
    await tester.pump();

    await _tapAndWait(tester, 'Next Step');
    expect(find.text('Use these photos anyway'), findsNothing);
  });

  Future<List<PartPhoto>? Function()> open(
    WidgetTester tester,
    List<PartPhoto> photos,
  ) async {
    List<PartPhoto>? used;
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: PhotoUploadScreen(
          logo: const SizedBox(width: 110),
          initialPhotos: photos,
          onCheckQuality: (photos) async => [
            for (final p in photos) PhotoQualityResult(p.id, const []),
          ],
          onContinue: (photos, primaryId) async => used = [
            ...photos.where((p) => p.id == primaryId),
            ...photos.where((p) => p.id != primaryId),
          ],
        ),
      ),
    );
    await tester.pump();
    return () => used;
  }

  testWidgets('every angle has a box, also without photos', (tester) async {
    await open(tester, []);
    for (final angle in ['Main', 'Back', 'Side', 'Top', 'Close-up']) {
      expect(find.text(angle), findsOneWidget);
    }
    expect(find.text('Add photo'), findsNWidgets(5));
    // Then the sixth box, for anything else.
    expect(find.text('Other Photos'), findsOneWidget);
    expect(find.text('(5 remaining)'), findsOneWidget);
    expect(find.byIcon(Icons.shopping_cart_outlined), findsNothing);
    expect(find.byIcon(Icons.notifications_none), findsNothing);
  });

  testWidgets('a tapped box gets the photo, from gallery or camera', (
    tester,
  ) async {
    final before = ImagePickerPlatform.instance;
    final picker = _FakePicker();
    ImagePickerPlatform.instance = picker;
    addTearDown(() => ImagePickerPlatform.instance = before);
    final used = await open(tester, []);

    await tester.tap(find.text('Side'));
    await tester.pumpAndSettle();
    await _tapAndWait(tester, 'Choose from gallery');
    await tester.pumpAndSettle();
    expect(find.text('Add photo'), findsNWidgets(4));

    await tester.tap(find.text('Main'));
    await tester.pumpAndSettle();
    await _tapAndWait(tester, 'Take a photo');
    await tester.pumpAndSettle();
    expect(picker.sources, [ImageSource.gallery, ImageSource.camera]);

    await _tapAndWait(tester, 'Next Step');
    // The main photo is the primary one, though it was added second.
    expect(used()?.map((p) => p.angle), [PhotoAngle.main, PhotoAngle.side]);
  });

  testWidgets('several from the gallery: the tapped box, then the empty ones', (
    tester,
  ) async {
    final before = ImagePickerPlatform.instance;
    ImagePickerPlatform.instance = _FakePicker(several: 3);
    addTearDown(() => ImagePickerPlatform.instance = before);
    await open(tester, []);
    // The boxes are the only way in.
    expect(find.text('Take Photo'), findsNothing);
    expect(find.text('Gallery'), findsNothing);

    await tester.tap(find.text('Top'));
    await tester.pumpAndSettle();
    await _tapAndWait(tester, 'Choose from gallery');
    await tester.pumpAndSettle();
    // Main, Back and Top are filled.
    expect(find.text('Add photo'), findsNWidgets(2));
    final empty = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(OutlinedButton),
            matching: find.byType(Text),
          ),
        )
        .map((text) => text.data);
    expect(empty, containsAll(['Side', 'Close-up']));
  });

  testWidgets('other photos stay out of the angle boxes, up to the limit', (
    tester,
  ) async {
    final before = ImagePickerPlatform.instance;
    ImagePickerPlatform.instance = _FakePicker(several: 3);
    addTearDown(() => ImagePickerPlatform.instance = before);
    final used = await open(tester, [_photo(0)]);

    await tester.tap(find.text('Other Photos'));
    await tester.pumpAndSettle();
    await _tapAndWait(tester, 'Choose from gallery');
    await tester.pumpAndSettle();
    expect(find.text('Extra photo'), findsNWidgets(3));
    // Back, Side, Top and Close-up are still to be filled.
    expect(find.text('Add photo'), findsNWidgets(4));
    expect(find.text('(1 remaining)'), findsOneWidget);

    await tester.tap(find.text('Other Photos'));
    await tester.pumpAndSettle();
    await _tapAndWait(tester, 'Take a photo');
    await tester.pumpAndSettle();
    expect(find.text('Other Photos'), findsNothing);

    await _tapAndWait(tester, 'Next Step');
    expect(used()?.map((p) => p.angle), [
      PhotoAngle.main,
      for (var i = 0; i < 4; i++) PhotoAngle.extra,
    ]);
  });

  testWidgets('a removed photo leaves its box empty', (tester) async {
    await open(tester, [for (var i = 0; i < 4; i++) _photo(i)]);
    expect(find.text('Add photo'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove photo').at(1));
    await tester.pump();
    expect(find.text('Add photo'), findsNWidgets(2));
    expect(find.text('Back'), findsOneWidget);
    expect(find.byTooltip('Remove photo'), findsNWidgets(3));
  });

  testWidgets('a photo moves to the empty box beside it', (tester) async {
    final used = await open(tester, [_photo(0), _photo(1)]);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move later'));
    await tester.pumpAndSettle();
    await _tapAndWait(tester, 'Next Step');
    expect(used()?.map((p) => (p.id, p.angle)), [
      ('p0', PhotoAngle.main),
      ('p1', PhotoAngle.side),
    ]);
  });

  testWidgets('with every box filled, more can be added', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: PhotoUploadScreen(
          logo: const SizedBox(width: 110),
          maxPhotos: 10,
          initialPhotos: [for (var i = 0; i < 5; i++) _photo(i)],
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Add photo'), findsNothing);
    expect(find.text('(5 remaining)'), findsOneWidget);
    await tester.tap(find.text('Other Photos'));
    await tester.pumpAndSettle();
    expect(find.text('Take a photo'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 390.0]) {
    testWidgets('the boxes fit a $width wide phone in French, large text', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: PhotoUploadScreen(
            logo: const SizedBox(width: 110),
            initialPhotos: [_photo(0)],
          ),
        ),
      );
      await tester.pump();
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  test('photos go back to the camera in their own places', () {
    final side = _photo(2), main = _photo(0);
    expect(photoSlots([side, main]), [main, null, side, null, null]);
  });
}
