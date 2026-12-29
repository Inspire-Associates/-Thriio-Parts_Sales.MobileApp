import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../common/auth/presentation/widgets/auth_ui.dart';
import '../../../ai_scan/presentation/screens/ai_results_screen.dart';
import '../../../ai_scan/presentation/screens/packaging_screen.dart';
import '../../../ai_scan/presentation/widgets/ai_top_bar.dart';
import '../../../dashboard/presentation/providers/seller_dashboard_providers.dart';
import '../../domain/seller_listing.dart';
import '../listing_submission.dart';
import '../providers/seller_listings_providers.dart';
import '../widgets/listing_widgets.dart';

/// How the packaging page was left.
sealed class AiPackagingAnswer {
  const AiPackagingAnswer();
}

/// Back to the review.
class AiPackagingBack extends AiPackagingAnswer {
  const AiPackagingBack(this.request);

  final AiResultsRequest request;
}

/// On to the price.
class AiPackagingDone extends AiPackagingAnswer {
  const AiPackagingDone(this.request);

  final AiResultsRequest request;
}

/// The part is a draft among the seller's listings.
class AiPackagingSaved extends AiPackagingAnswer {
  const AiPackagingSaved();
}

/// The packaging step of adding a part. "Save & Continue Later" keeps the
/// part as a draft.
class AiPackagingScreen extends ConsumerStatefulWidget {
  const AiPackagingScreen({
    super.key,
    required this.topBar,
    required this.request,
    required this.onAnswer,
  });

  final AiTopBar topBar;
  final AiResultsRequest request;
  final ValueChanged<AiPackagingAnswer> onAnswer;

  @override
  ConsumerState<AiPackagingScreen> createState() => _AiPackagingScreenState();
}

class _AiPackagingScreenState extends ConsumerState<AiPackagingScreen> {
  var _saving = false;

  Future<void> _save(AiResultsRequest request) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      final prepared = await prepareListing(
        ref.read(listingCatalogueRepositoryProvider),
        request,
      );
      if (!mounted) return;
      final (listing: _, :problem) = await submitNewListing(
        ref.read(sellerListingsRepositoryProvider),
        prepared.listing(request),
        publish: false,
      );
      if (!mounted) return;
      ref.invalidate(sellerListingsProvider);
      ref.invalidate(sellerDashboardProvider);
      showAuthSnackBar(
        context,
        problem == null
            ? l10n.packagingSaved
            : l10n.addPartSavedAsDraft(listingFailureMessage(l10n, problem)),
      );
      widget.onAnswer(const AiPackagingSaved());
    } on ListingFailure catch (failure) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAuthSnackBar(context, listingFailureMessage(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) => PackagingScreen(
    topBar: widget.topBar,
    request: widget.request,
    saving: _saving,
    onBack: (request) => widget.onAnswer(AiPackagingBack(request)),
    onContinue: (request) => widget.onAnswer(AiPackagingDone(request)),
    onSaveForLater: _save,
  );
}
