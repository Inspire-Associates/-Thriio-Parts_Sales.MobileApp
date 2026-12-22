import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../models/part_summary.dart';

/// A part's photo: from the API, shipped with the app, or its icon when
/// there is none or it fails to load.
class PartPicture extends StatelessWidget {
  const PartPicture({
    super.key,
    required this.part,
    this.fit = BoxFit.contain,
    this.iconSize = 42,
  });

  final PartSummary part;
  final BoxFit fit;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final fallback = Center(
      child: Icon(part.icon, size: iconSize, color: AppColors.secondary),
    );
    final url = part.imageUrl;
    if (url != null && url.isNotEmpty) {
      return Image.network(
        resolveMediaUrl(url),
        fit: fit,
        semanticLabel: part.name,
        errorBuilder: (_, _, _) => fallback,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : fallback,
      );
    }
    final asset = part.imageAsset;
    if (asset != null) {
      return Image.asset(
        asset,
        fit: fit,
        semanticLabel: part.name,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return fallback;
  }
}
