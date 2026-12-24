import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:thriio/features/seller/ai_scan/presentation/screens/photo_upload_screen.dart';
import 'package:thriio/features/seller/listings/data/seller_listings_repository.dart';
import 'package:thriio/features/seller/listings/presentation/providers/seller_listings_providers.dart';
import 'package:thriio/features/seller/listings/presentation/screens/part_photo_review_screen.dart';

// A valid 1x1 PNG, so the photos can be decoded.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

PartPhoto _photo(int i) => PartPhoto(
  id: 'p$i',
  angle: PhotoAngle.values[i],
  file: XFile.fromData(Uint8List.fromList(_png), name: 'p$i.png'),
);

void main() {
  testWidgets(
    'a warning can be used anyway: back to the listing, primary first',
    (tester) async {
      List<PartPhoto>? returned;
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    returned = await context.push<List<PartPhoto>>(
                      '/review',
                      extra: PhotoReviewRequest(
                        photos: [_photo(0), _photo(1)],
                        results: const {
                          'p0': <PhotoIssue>[],
                          'p1': [PhotoIssue.blurry],
                        },
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/review',
            builder: (context, state) => PartPhotoReviewScreen(
              logo: const SizedBox(width: 110),
              initialPhotos: (state.extra as PhotoReviewRequest).photos,
              initialResults: (state.extra as PhotoReviewRequest).results,
            ),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sellerListingsRepositoryProvider.overrideWithValue(
              FakeSellerListingsRepository(),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Open'));
      await tester.pump();

      for (
        var i = 0;
        i < 20 && find.text('Use these photos anyway').evaluate().isEmpty;
        i++
      ) {
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pump();
      }
      await tester.tap(find.text('Use these photos anyway'));
      await tester.pump();

      expect(returned?.map((p) => p.id), ['p0', 'p1']);
    },
  );
}
