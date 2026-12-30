import 'package:flutter/material.dart';

import '../../../../../core/network/api_client.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../dashboard/presentation/widgets/dashboard_widgets.dart';
import '../../../registration/presentation/widgets/seller_ui.dart';
import '../../domain/seller_listing.dart';
import '../providers/seller_listings_providers.dart';

/// Why [text] is not a stock quantity (1 to [maxListingQuantity]), or null.
String? listingQuantityError(AppLocalizations l10n, String? text) {
  final quantity = int.tryParse((text ?? '').trim());
  return quantity == null || quantity < 1 || quantity > maxListingQuantity
      ? l10n.listingQuantityInvalid(maxListingQuantity)
      : null;
}

/// Asks where photos come from; null when the seller backs out.
Future<ListingPhotoSource?> askListingPhotoSource(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  Widget option(ListingPhotoSource source, IconData icon, String text) =>
      ListTile(
        leading: Icon(icon),
        title: Text(text),
        onTap: () => Navigator.of(context).pop(source),
      );
  return showModalBottomSheet<ListingPhotoSource>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          option(
            ListingPhotoSource.camera,
            Icons.photo_camera_outlined,
            l10n.listingPhotoCamera,
          ),
          option(
            ListingPhotoSource.gallery,
            Icons.photo_library_outlined,
            l10n.listingPhotoGallery,
          ),
          option(
            ListingPhotoSource.file,
            Icons.upload_file_outlined,
            l10n.listingPhotoFile,
          ),
        ],
      ),
    ),
  );
}

String listingStatusLabel(AppLocalizations l10n, ListingStatus status) =>
    switch (status) {
      ListingStatus.draft => l10n.listingStatusDraft,
      ListingStatus.published => l10n.listingStatusPublished,
      ListingStatus.reserved => l10n.listingStatusReserved,
      ListingStatus.sold => l10n.listingStatusSold,
      ListingStatus.archived => l10n.listingStatusArchived,
    };

String listingConditionLabel(
  AppLocalizations l10n,
  ListingCondition condition,
) => switch (condition) {
  ListingCondition.brandNew => l10n.listingConditionNew,
  ListingCondition.used => l10n.listingConditionUsed,
  ListingCondition.refurbished => l10n.listingConditionRefurbished,
};

String listingFailureMessage(AppLocalizations l10n, ListingFailure failure) =>
    switch (failure.reason) {
      ListingFailureReason.notEditable => l10n.listingErrorNotEditable,
      ListingFailureReason.incomplete => l10n.listingErrorIncomplete,
      ListingFailureReason.notVerified => l10n.listingErrorNotVerified,
      ListingFailureReason.tooManyPhotos => l10n.listingErrorTooManyPhotos(
        maxListingPhotos,
      ),
      ListingFailureReason.invalidImage => l10n.listingErrorInvalidImage,
      ListingFailureReason.wrongStatus => l10n.listingErrorWrongStatus,
      ListingFailureReason.catalogueUnavailable => l10n.listingErrorCatalogue,
      ListingFailureReason.sessionExpired => l10n.authSessionExpired,
      ListingFailureReason.network => l10n.authNetworkError,
    };

/// The listing's state as a coloured pill.
class ListingStatusPill extends StatelessWidget {
  const ListingStatusPill({super.key, required this.status});

  final ListingStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (icon, color, background) = switch (status) {
      ListingStatus.draft => (
        Icons.edit_note_rounded,
        AppColors.darkPurple,
        AppColors.lavender,
      ),
      ListingStatus.published => (
        Icons.storefront_rounded,
        SellerColors.green,
        SellerColors.greenSoft,
      ),
      ListingStatus.reserved => (
        Icons.hourglass_empty_rounded,
        SellerColors.amber,
        SellerColors.amberSoft,
      ),
      ListingStatus.sold => (
        Icons.check_circle_outline_rounded,
        AppColors.darkTeal,
        AppColors.mint,
      ),
      ListingStatus.archived => (
        Icons.inventory_2_outlined,
        AppColors.textSecondary,
        AppColors.background,
      ),
    };
    return DashboardPill(
      label: listingStatusLabel(l10n, status),
      icon: icon,
      color: color,
      background: background,
    );
  }
}

/// The brand of a part, with its logo when the app has it.
class ListingBrand extends StatelessWidget {
  const ListingBrand(this.name, {super.key});

  final String name;

  static const _red = Color(0xFFEB0A1E);
  static const _logos = {
    'toyota': ('assets/images/my_inventory/toyota.png', _red),
    'honda': ('assets/images/my_inventory/honda.png', _red),
    'suzuki': ('assets/images/my_inventory/suzuki.png', Color(0xFF00007A)),
  };

  @override
  Widget build(BuildContext context) {
    final known = _logos[name.toLowerCase()];
    final text = Text(
      known == null ? name : name.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: known?.$2 ?? const Color(0xFF0B0A5E),
        fontSize: known == null ? 13 : 14,
        height: 1.2,
        letterSpacing: -0.2,
        fontWeight: known == null ? FontWeight.w600 : FontWeight.w800,
      ),
    );
    if (known == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        ExcludeSemantics(child: Image.asset(known.$1, height: 13)),
        Flexible(child: text),
      ],
    );
  }
}

/// A listing photo from the API, the phone or the samples; a part icon
/// when there is none.
class ListingPicture extends StatelessWidget {
  const ListingPicture({
    super.key,
    required this.photo,
    this.size = 72,
    this.radius = 12,
  });

  final ListingPhoto? photo;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    Widget placeholder() => ColoredBox(
      color: AppColors.lavender,
      child: Icon(
        Icons.photo_camera_outlined,
        color: AppColors.darkPurple,
        size: size * 0.38,
      ),
    );

    final photo = this.photo;
    final Widget image;
    if (photo == null) {
      image = placeholder();
    } else if (photo.bytes case final bytes?) {
      image = Image.memory(
        bytes,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder(),
      );
    } else if (photo.asset case final asset?) {
      image = Image.asset(
        asset,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder(),
      );
    } else {
      image = Image.network(
        resolveMediaUrl(photo.url ?? ''),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder(),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: ColoredBox(color: AppColors.white, child: image),
      ),
    );
  }
}
