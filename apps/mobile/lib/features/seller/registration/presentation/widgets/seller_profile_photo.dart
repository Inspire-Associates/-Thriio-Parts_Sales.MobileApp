import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/account/presentation/widgets/editable_photo.dart';
import '../../../../common/auth/domain/repositories/auth_repository.dart';
import '../../../../common/auth/presentation/providers/current_user_provider.dart';
import 'seller_ui.dart';

/// The seller's profile image next to the business: tap to take a photo,
/// choose one or upload a file. The store tile until one is set.
class SellerProfilePhoto extends ConsumerWidget {
  const SellerProfilePhoto({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final tile = SellerBusinessTile(size: size);
    // Uploading needs a session.
    if (user == null) return tile;

    return EditablePhoto(
      kind: AccountImage.avatar,
      user: user,
      size: size,
      placeholder: tile,
    );
  }
}
