import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../ai_scan/domain/ai_identification.dart';
import '../../ai_scan/presentation/screens/ai_results_screen.dart';
import '../../ai_scan/presentation/screens/photo_upload_screen.dart'
    show PartPhoto;
import 'screens/ai_packaging_screen.dart';
import 'screens/ai_publish_screen.dart';
import 'screens/listing_preview_screen.dart';
import 'screens/new_listing_screen.dart' show NewListingPrefill;
import 'screens/part_photo_review_screen.dart' show PhotoReviewRequest;

/// How adding a part ended: the listing to show, with what the AI had found
/// when it was used, or no id when the part was saved for later.
typedef AddPartEnd = ({String? listingId, AiIdentification? found});

/// The "+" and every "Add part" button: the Add part page with its two tabs,
/// "AI mode" and "Manual", then "Listing Published!".
Future<void> startAddPart(BuildContext context) =>
    _addPart(GoRouter.of(context));

/// "Add Another Part", in place of the page it is on.
Future<void> addAnotherPart(BuildContext context) {
  final router = GoRouter.of(context);
  if (router.canPop()) {
    router.pop();
  } else {
    router.go(AppRoutes.sellerListings);
  }
  return _addPart(router);
}

Future<void> _addPart(GoRouter router) async {
  final end = await router.push<AddPartEnd>(AppRoutes.sellerAddPart);
  if (end case (listingId: final id?, :final found)) {
    await router.push(AppRoutes.sellerListingPublished(id), extra: found);
  }
}

/// The AI steps once the photos are checked: analysis, review, packaging,
/// price, then the preview, which publishes. The listing form only opens when something is missing.
/// Back on any step returns to the one before it; null when that is the
/// photos.
Future<AddPartEnd?> addPartFromPhotos(
  BuildContext context,
  List<PartPhoto> photos,
) async {
  final result = await GoRouter.of(context)
      .push<AiIdentification>(AppRoutes.sellerAiAnalysis, extra: photos);
  if (result == null || !context.mounted) return null;
  return _reviewAndPublish(
    context,
    AiResultsRequest(photos: photos, result: result),
  );
}

/// The photos and their quality check again, from the review. Null when the
/// seller backs out.
Future<List<PartPhoto>?> editPartPhotos(
  BuildContext context,
  List<PartPhoto> photos,
) => context.push<List<PartPhoto>>(
  AppRoutes.sellerPhotoUpload,
  extra: PhotoReviewRequest(photos: photos, primaryId: photos.firstOrNull?.id),
);

/// The review, then the packaging and the price. Null when the seller goes
/// back from the review.
Future<AddPartEnd?> _reviewAndPublish(
  BuildContext context,
  AiResultsRequest request,
) async {
  final router = GoRouter.of(context);
  while (context.mounted) {
    final reviewed = await router.push<AiResultsRequest>(
      AppRoutes.sellerAiResults,
      extra: request,
    );
    if (reviewed == null || !context.mounted) return null;
    request = reviewed;

    var packing = true;
    while (packing && context.mounted) {
      final answer = await router.push<AiPackagingAnswer>(
        AppRoutes.sellerPackaging,
        extra: request,
      );
      if (!context.mounted) return null;
      switch (answer) {
        case AiPackagingSaved():
          return (listingId: null, found: null);
        case AiPackagingBack():
          request = answer.request;
          packing = false;
        case AiPackagingDone():
          final (:listingId, request: priced, :edit) = await _price(
            context,
            answer.request,
          );
          if (listingId != null) {
            return (listingId: listingId, found: priced.result);
          }
          // Back: the packaging again.
          request = priced;
          // "Edit Listing" on the preview: the review has the details.
          if (edit) packing = false;
        case null:
          packing = false;
      }
    }
  }
  return null;
}

/// The price, or the form when there is none to suggest. No id when the
/// seller goes back; the request then has the price they had set. `edit` when
/// they asked for the details from the preview.
Future<({String? listingId, AiResultsRequest request, bool edit})> _price(
  BuildContext context,
  AiResultsRequest request,
) async {
  final router = GoRouter.of(context);
  if (request.result.price == null) {
    final id = await router.push<String>(
      AppRoutes.sellerNewListing,
      extra: NewListingPrefill(
        photos: [for (final photo in request.photos) ?photo.file],
        details: request.details.copyWith(fitments: request.tickedFitments),
        vehicles: request.tickedVehicles,
      ),
    );
    return (listingId: id, request: request, edit: false);
  }

  while (context.mounted) {
    final answer = await router.push<Object>(
      AppRoutes.sellerPriceRecommendation,
      extra: request,
    );
    switch (answer) {
      case AiListingPreview(:final part):
        request = answer.request;
        final seen = await router.push<ListingPreviewAnswer>(
          AppRoutes.sellerListingPreview,
          extra: ListingPreviewRequest(
            part: part,
            brandLogo: request.brandLogo,
            withAi: true,
          ),
        );
        // Back from the preview: the price again.
        if (seen case (:final listingId, :final edit)) {
          return (listingId: listingId, request: request, edit: edit);
        }
      case AiListingForm():
        request = answer.request;
        final id = await router.push<String>(
          AppRoutes.sellerNewListing,
          extra: answer.prefill,
        );
        // Back from the form: the price again.
        if (id != null) return (listingId: id, request: request, edit: false);
      case AiResultsRequest():
        return (listingId: null, request: answer, edit: false);
      default:
        return (listingId: null, request: request, edit: false);
    }
  }
  return (listingId: null, request: request, edit: false);
}
