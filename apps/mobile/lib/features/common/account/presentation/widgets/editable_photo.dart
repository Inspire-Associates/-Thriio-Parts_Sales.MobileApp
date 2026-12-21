import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/network/api_client.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../auth/presentation/providers/auth_repository_provider.dart';
import '../../../auth/presentation/providers/current_user_provider.dart';
import '../../../auth/presentation/widgets/auth_ui.dart';
import '../../application/account_controller.dart';
import '../../../registration/presentation/widgets/authorized_id_upload.dart';
import 'account_widgets.dart';

enum _PhotoAction { camera, gallery, file, remove }

/// Same limit as the server.
const int _maxImageBytes = 8 * 1024 * 1024;

/// The profile photo or the workshop logo, with a button to take, choose,
/// upload from a file or remove it.
class EditablePhoto extends ConsumerStatefulWidget {
  const EditablePhoto({
    super.key,
    required this.kind,
    required this.user,
    this.size = 96,
    this.placeholder,
  });

  final AccountImage kind;
  final AuthUser user;
  final double size;

  /// Shown in a rounded square while there is no profile photo (the
  /// seller's business tile). Null: the round avatar with the initial.
  final Widget? placeholder;

  @override
  ConsumerState<EditablePhoto> createState() => _EditablePhotoState();
}

class _EditablePhotoState extends ConsumerState<EditablePhoto> {
  bool _busy = false;

  Future<void> _edit(bool hasPhoto) async {
    final l10n = AppLocalizations.of(context);

    final action = await showModalBottomSheet<_PhotoAction>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) {
        Widget option(_PhotoAction value, IconData icon, String label) =>
            ListTile(
              leading: Icon(
                icon,
                color: value == _PhotoAction.remove
                    ? AppColors.error
                    : AppColors.darkTeal,
              ),
              title: Text(label),
              onTap: () => Navigator.of(sheetContext).pop(value),
            );

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              option(
                _PhotoAction.camera,
                Icons.photo_camera_outlined,
                l10n.photoTake,
              ),
              option(
                _PhotoAction.gallery,
                Icons.photo_library_outlined,
                l10n.photoChoose,
              ),
              option(
                _PhotoAction.file,
                Icons.upload_file_rounded,
                l10n.photoUploadFile,
              ),
              if (hasPhoto)
                option(
                  _PhotoAction.remove,
                  Icons.delete_outline_rounded,
                  l10n.photoRemove,
                ),
            ],
          ),
        );
      },
    );

    if (action == null || !mounted) return;

    final repository = ref.read(authRepositoryProvider);

    try {
      if (action == _PhotoAction.remove) {
        setState(() => _busy = true);
        await repository.removeImage(widget.kind);
      } else if (action == _PhotoAction.file) {
        // From Files / Drive / downloads, not only the photo gallery.
        final PickedDocument? file;
        try {
          file = await ref
              .read(documentPickerProvider)
              .pick(
                extensions: const ['jpg', 'jpeg', 'png', 'webp'],
                maxBytes: _maxImageBytes,
              );
        } on DocumentPickFailure {
          if (mounted) showAuthSnackBar(context, l10n.photoInvalid);
          return;
        }
        if (file == null || !mounted) return;

        setState(() => _busy = true);
        await repository.uploadImage(
          widget.kind,
          file.bytes,
          filename: file.fileName,
        );
      } else {
        // Shrunk on the phone first: less data to upload, and iPhone HEIC
        // photos come back as JPEG.
        final file = await ImagePicker().pickImage(
          source: action == _PhotoAction.camera
              ? ImageSource.camera
              : ImageSource.gallery,
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 85,
        );
        if (file == null || !mounted) return;

        setState(() => _busy = true);
        await repository.uploadImage(
          widget.kind,
          await file.readAsBytes(),
          filename: file.name,
        );
      }

      if (!mounted) return;
      ref.invalidate(accountDetailsProvider);
      showAuthSnackBar(
        context,
        action == _PhotoAction.remove ? l10n.photoRemoved : l10n.photoSaved,
      );
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      showAuthSnackBar(
        context,
        failure.reason == AuthFailureReason.notAvailable
            ? l10n.photoNeedsServer
            : authFailureMessage(l10n, failure),
      );
    } on PlatformException {
      // Camera or photo access was refused.
      if (mounted) showAuthSnackBar(context, l10n.photoNoAccess);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLogo = widget.kind == AccountImage.logo;
    final size = widget.size;

    final url = isLogo
        ? ref.watch(accountDetailsProvider).value?.workshop?.logoUrl
        : ref.watch(currentUserProvider)?.avatarUrl;
    final label = isLogo ? l10n.photoWorkshopLogo : l10n.photoProfile;

    final square = widget.placeholder;
    final Widget picture = square != null && !isLogo
        ? Container(
            width: size,
            height: size,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
            child: url == null
                ? square
                : Image.network(
                    resolveMediaUrl(url),
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => square,
                  ),
          )
        : isLogo
        ? Container(
            width: size,
            height: size,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: _logo(url),
          )
        : UserAvatar(
            user: ref.watch(currentUserProvider) ?? widget.user,
            size: size,
            color: AppColors.secondary,
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: label,
          child: GestureDetector(
            onTap: _busy ? null : () => _edit(url != null),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                picture,
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.darkTeal,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 2),
                    ),
                    child: _busy
                        ? const Padding(
                            padding: EdgeInsets.all(8),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : const Icon(
                            Icons.photo_camera_rounded,
                            size: 18,
                            color: AppColors.white,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _logo(String? url) {
    const placeholder = Icon(
      Icons.storefront_outlined,
      size: 40,
      color: AppColors.secondary,
    );
    if (url == null) return placeholder;

    return Image.network(
      resolveMediaUrl(url),
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
