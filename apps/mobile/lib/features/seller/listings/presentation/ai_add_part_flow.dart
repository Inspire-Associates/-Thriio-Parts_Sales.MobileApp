import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../../app/router/app_routes.dart';
import '../../ai_scan/domain/ai_identification.dart';
import '../../ai_scan/presentation/screens/ai_results_screen.dart';
import '../../ai_scan/presentation/screens/photo_upload_screen.dart'
    show PartPhoto;
import 'screens/new_listing_screen.dart' show NewListingPrefill;
import 'screens/part_photo_review_screen.dart' show PhotoReviewRequest;

/// Adding a part with the AI: camera, quality check, analysis, results, the
/// label's text, the vehicles it fits, the price, then the listing form with what was
/// found. Back on any step returns to the one before it, with the photos kept.
Future<void> startAiAddPart(BuildContext context) async {
  final router = GoRouter.of(context);
  var photos = const <XFile>[];

  while (context.mounted) {
    final taken = await router.push<List<XFile>>(
      AppRoutes.sellerCapturePhotos,
      extra: photos,
    );
    if (taken == null || taken.isEmpty || !context.mounted) return;
    photos = taken;

    // Back from the analysis or its results: the photos can be changed.
    while (context.mounted) {
      final reviewed = await router.push<List<PartPhoto>>(
        AppRoutes.sellerPhotoUpload,
        extra: PhotoReviewRequest.captured(photos),
      );
      if (!context.mounted) return;
      if (reviewed == null) break;
      photos = [for (final photo in reviewed) photo.file!];

      final result = await router.push<AiIdentification>(
        AppRoutes.sellerAiAnalysis,
      );
      if (!context.mounted) return;
      if (result == null) continue;

      final prefill = await _showResults(
        context,
        AiResultsRequest(photos: reviewed, result: result),
      );
      if (!context.mounted) return;
      if (prefill == null) continue;

      await router.push(AppRoutes.sellerNewListing, extra: prefill);
      return;
    }
  }
}

/// The photos through the camera and the quality check again, from the
/// results. Null when the seller backs out.
Future<List<PartPhoto>?> editPartPhotos(
  BuildContext context,
  List<PartPhoto> photos,
) async {
  final router = GoRouter.of(context);
  final taken = await router.push<List<XFile>>(
    AppRoutes.sellerCapturePhotos,
    extra: [for (final photo in photos) ?photo.file],
  );
  if (taken == null || taken.isEmpty) return null;
  return router.push<List<PartPhoto>>(
    AppRoutes.sellerPhotoUpload,
    extra: PhotoReviewRequest.captured(taken),
  );
}

/// The identification, then what was read from the label, the vehicles the
/// part fits and the price to ask, when there are any. What the form starts
/// with, or null when the seller goes back from the first page.
Future<NewListingPrefill?> _showResults(
  BuildContext context,
  AiResultsRequest request,
) async {
  final router = GoRouter.of(context);
  var page = 0;
  while (context.mounted) {
    final pages = [
      AppRoutes.sellerAiResults,
      if (request.result.ocr != null) AppRoutes.sellerOcrResults,
      if (request.compatibility != null) AppRoutes.sellerCompatibility,
      if (request.result.price != null) AppRoutes.sellerPriceRecommendation,
    ];
    if (page >= pages.length) {
      return NewListingPrefill(
        photos: [for (final photo in request.photos) ?photo.file],
        details: request.details.copyWith(fitments: request.confirmedFitments),
        vehicles: request.confirmedVehicles ?? const [],
      );
    }

    final answer = await router.push<Object>(pages[page], extra: request);
    switch (answer) {
      case AiResultsRequest():
        request = answer;
        page++;
      case AiResultsBack():
        request = answer.request;
        page--;
      default:
        // Back: the page before, or out.
        if (page == 0) return null;
        page--;
    }
  }
  return null;
}
