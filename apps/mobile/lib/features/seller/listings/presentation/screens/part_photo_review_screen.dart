import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../ai_scan/presentation/screens/photo_upload_screen.dart';
import '../../domain/seller_listing.dart' show maxListingPhotos;
import '../providers/seller_listings_providers.dart';

/// What the review opens with: the photos and the check's answers.
class PhotoReviewRequest {
  const PhotoReviewRequest({required this.photos, required this.results});

  /// The photos the camera handed back, in the order of the guided angles.
  PhotoReviewRequest.captured(List<XFile> files)
    : photos = [
        for (var i = 0; i < files.length; i++)
          PartPhoto(
            id: 'photo-$i',
            angle: i < 5 ? PhotoAngle.values[i] : PhotoAngle.extra,
            file: files[i],
          ),
      ],
      results = null;

  final List<PartPhoto> photos;
  final Map<String, List<PhotoIssue>>? results;
}

/// The review step of Add part. The photos are checked through the API; the
/// photos the seller keeps go back to the listing, the primary one first.
class PartPhotoReviewScreen extends ConsumerWidget {
  const PartPhotoReviewScreen({
    super.key,
    required this.logo,
    required this.initialPhotos,
    this.initialResults,
  });

  final Widget logo;
  final List<PartPhoto> initialPhotos;
  final Map<String, List<PhotoIssue>>? initialResults;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listings = ref.read(sellerListingsRepositoryProvider);
    return PhotoUploadScreen(
      logo: logo,
      initialPhotos: initialPhotos,
      initialResults: initialResults,
      maxPhotos: maxListingPhotos,
      onCheckQuality: (photos) async {
        final checked = await listings.checkPhotoQuality([
          for (final photo in photos)
            (
              bytes: await photo.file!.readAsBytes(),
              filename: photo.file!.name.isEmpty
                  ? 'photo.jpg'
                  : photo.file!.name,
            ),
        ]);
        return [
          for (var i = 0; i < photos.length; i++)
            PhotoQualityResult(photos[i].id, [
              for (final code in checked[i]) PhotoIssue.fromCode(code),
            ]),
        ];
      },
      onContinue: (photos, primaryId) async => context.pop<List<PartPhoto>>([
        ...photos.where((photo) => photo.id == primaryId),
        ...photos.where((photo) => photo.id != primaryId),
      ]),
    );
  }
}
