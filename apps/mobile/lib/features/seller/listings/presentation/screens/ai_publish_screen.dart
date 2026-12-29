import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../ai_scan/presentation/screens/ai_results_screen.dart';
import '../../../ai_scan/presentation/screens/price_recommendation_screen.dart';
import '../../../ai_scan/presentation/widgets/ai_top_bar.dart';
import '../../domain/seller_listing.dart';
import '../listing_submission.dart';
import '../providers/seller_listings_providers.dart';
import 'new_listing_screen.dart' show NewListingPrefill;

/// How the price page was left, other than back.
sealed class AiPublishAnswer {
  const AiPublishAnswer();
}

/// On to the preview: nothing is missing.
class AiListingPreview extends AiPublishAnswer {
  const AiListingPreview({required this.request, required this.part});

  /// To come back to this page with.
  final AiResultsRequest request;
  final NewListing part;
}

/// On to the listing form, to add what is missing.
class AiListingForm extends AiPublishAnswer {
  const AiListingForm({required this.request, required this.prefill});

  /// To come back to this page with.
  final AiResultsRequest request;
  final NewListingPrefill prefill;
}

/// The price of a part added with the AI, before its preview. What the listing
/// needs is looked up when the page opens; when something is missing the
/// button leads to the form instead.
class AiPublishScreen extends ConsumerStatefulWidget {
  const AiPublishScreen({
    super.key,
    required this.topBar,
    required this.request,
    required this.onAnswer,
    this.onBack,
  });

  final AiTopBar topBar;

  /// Its result has a price.
  final AiResultsRequest request;
  final ValueChanged<AiPublishAnswer> onAnswer;

  /// With the seller's price.
  final ValueChanged<AiResultsRequest>? onBack;

  @override
  ConsumerState<AiPublishScreen> createState() => _AiPublishScreenState();
}

class _AiPublishScreenState extends ConsumerState<AiPublishScreen> {
  /// Null until the category, vehicles and photos are looked up.
  PreparedListing? _prepared;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  List<XFile> get _files => [
    for (final photo in widget.request.photos) ?photo.file,
  ];

  Future<void> _prepare() async {
    final prepared = await prepareListing(
      ref.read(listingCatalogueRepositoryProvider),
      widget.request,
    );
    if (mounted) setState(() => _prepared = prepared);
  }

  void _openForm(AiResultsRequest request, PreparedListing prepared) {
    widget.onAnswer(
      AiListingForm(
        request: request,
        prefill: NewListingPrefill(
          photos: _files,
          details: request.details.copyWith(
            categoryId: prepared.categoryId,
            fitments: prepared.fitments,
          ),
          vehicles: prepared.unmatched,
          showMissing: true,
        ),
      ),
    );
  }

  /// [request] has the price.
  void _continue(AiResultsRequest request) {
    final prepared = _prepared;
    if (prepared == null) return;
    final part = prepared.listing(request);
    if (part.missing.isNotEmpty) return _openForm(request, prepared);
    widget.onAnswer(AiListingPreview(request: request, part: part));
  }

  @override
  Widget build(BuildContext context) {
    final prepared = _prepared;
    return PriceRecommendationScreen(
      topBar: widget.topBar,
      request: widget.request,
      check: prepared == null
          ? null
          : ListingCheck(
              unmatched: prepared.unmatched,
              // The price is chosen on the page itself.
              missing: prepared.listing(widget.request).missing
                ..remove(ListingField.price),
            ),
      onContinue: _continue,
      onBack: widget.onBack,
    );
  }
}
