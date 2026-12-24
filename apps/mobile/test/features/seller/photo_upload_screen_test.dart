import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:thriio/features/seller/ai_scan/presentation/screens/photo_upload_screen.dart';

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
}
