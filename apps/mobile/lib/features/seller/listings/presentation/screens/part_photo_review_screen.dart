import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../ai_scan/presentation/screens/photo_upload_screen.dart';
import '../../domain/seller_listing.dart' show maxListingPhotos;
import '../providers/seller_listings_providers.dart';

/// What the review opens with: the photos and the check's answers.
class PhotoReviewRequest {
  const PhotoReviewRequest({
    required this.photos,
    this.results,
    this.primaryId,
    this.confirmLeave = false,
  });

  /// The photos the camera handed back: the guided angles, null where there
  /// is no photo, then the extras. [primary] is the seller's earlier choice.
  factory PhotoReviewRequest.captured(List<XFile?> files, {XFile? primary}) {
    final photos = [
      for (final (i, file) in files.indexed)
        if (file != null)
          PartPhoto(
            id: 'photo-$i',
            angle: i < 5 ? PhotoAngle.values[i] : PhotoAngle.extra,
            file: file,
          ),
    ];
    return PhotoReviewRequest(
      photos: photos,
      primaryId: photos
          .where((photo) => identical(photo.file, primary))
          .firstOrNull
          ?.id,
    );
  }

  final List<PartPhoto> photos;

  /// Null: the first photo is the primary one.
  final String? primaryId;

  /// Going back would lose the photos: ask first.
  final bool confirmLeave;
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
    this.initialPrimaryId,
    this.confirmLeave = false,
    this.tabKey,
    this.onPhotos,
  });

  final Widget logo;
  final List<PartPhoto> initialPhotos;
  final Map<String, List<PhotoIssue>>? initialResults;
  final String? initialPrimaryId;
  final bool confirmLeave;

  /// As a tab of the Add part page: lets that page ask about the photos.
  final GlobalKey? tabKey;

  /// Takes the checked photos, the primary one first, with this screen still
  /// open. Null: they are handed back to the screen that opened this one.
  final Future<void> Function(List<PartPhoto> photos)? onPhotos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listings = ref.read(sellerListingsRepositoryProvider);
    return PhotoUploadScreen(
      key: tabKey,
      embedded: tabKey != null,
      logo: logo,
      initialPhotos: initialPhotos,
      initialResults: initialResults,
      initialPrimaryId: initialPrimaryId,
      confirmLeave: confirmLeave,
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
      onContinue: (photos, primaryId) async {
        final ordered = [
          ...photos.where((photo) => photo.id == primaryId),
          ...photos.where((photo) => photo.id != primaryId),
        ];
        if (onPhotos case final onPhotos?) return onPhotos(ordered);
        context.pop<List<PartPhoto>>(ordered);
      },
    );
  }
}
