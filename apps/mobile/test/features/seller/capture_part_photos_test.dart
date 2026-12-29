import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:thriio/features/seller/ai_scan/presentation/screens/capture_part_photos_screen.dart';

// A valid 1x1 PNG, so the photos can be drawn.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

XFile _photo(String name) =>
    XFile.fromData(Uint8List.fromList(_png), name: name);

void main() {
  testWidgets('shows the photos it was given and returns them all', (
    tester,
  ) async {
    List<XFile?>? returned;
    await tester.pumpWidget(
      MaterialApp(
        home: CapturePartPhotosScreen(
          logo: const SizedBox(width: 110),
          initialPhotos: [_photo('a.png'), _photo('b.png')],
          onContinue: (photos) async => returned = photos,
        ),
      ),
    );
    await tester.pump();

    // Two photos are kept; the next slot is the one to fill.
    expect(find.text('Continue (2/10)'), findsOneWidget);
    expect(find.text('Back View (2/5)'), findsNothing);

    await tester.tap(find.text('Continue (2/10)'));
    await tester.pump();
    expect(returned, hasLength(2));
  });

  testWidgets('a photo keeps its angle when an angle is skipped', (
    tester,
  ) async {
    List<XFile?>? returned;
    final side = _photo('side.png');
    await tester.pumpWidget(
      MaterialApp(
        home: CapturePartPhotosScreen(
          logo: const SizedBox(width: 110),
          initialPhotos: [null, null, side, null, null],
          onContinue: (photos) async => returned = photos,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Continue (1/10)'));
    await tester.pump();
    expect(returned, [null, null, side]);
  });

  testWidgets('goes past the five angles up to the maximum', (tester) async {
    List<XFile?>? returned;
    await tester.pumpWidget(
      MaterialApp(
        home: CapturePartPhotosScreen(
          logo: const SizedBox(width: 110),
          initialPhotos: [for (var i = 0; i < 5; i++) _photo('$i.png')],
          onContinue: (photos) async => returned = photos,
        ),
      ),
    );
    await tester.pump();

    // All five angles are full, so an extra slot is offered.
    expect(find.text('Continue (5/10)'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);

    await tester.tap(find.text('Continue (5/10)'));
    await tester.pump();
    expect(returned, hasLength(5));
  });

  testWidgets('shows the five angles and moves between them', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CapturePartPhotosScreen(
          logo: const SizedBox(width: 110),
          preview: true,
          onContinue: (_) async {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Capture Part Photos'), findsOneWidget);
    expect(find.text('Main View (1/5)'), findsOneWidget);

    await tester.tap(find.text('Back').first);
    await tester.pump();
    expect(find.text('Back View (2/5)'), findsOneWidget);
  });
}
