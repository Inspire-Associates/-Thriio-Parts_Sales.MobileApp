import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/workshop_registration.dart';
import '../../../auth/presentation/widgets/auth_ui.dart';

/// Same limit as the server.
const int kMaxDocumentBytes = 10 * 1024 * 1024;

/// A file chosen on the device.
class PickedDocument {
  const PickedDocument({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;
}

enum DocumentPickProblem { invalid, tooLarge }

class DocumentPickFailure implements Exception {
  const DocumentPickFailure(this.problem);

  final DocumentPickProblem problem;
}

/// What the verification documents accept.
const List<String> kDocumentExtensions = ['pdf', 'jpg', 'jpeg', 'png'];

/// Opens the device's file picker. Replaced in tests.
abstract interface class DocumentPicker {
  /// A file with one of [extensions], at most [maxBytes]. Null when the
  /// picker is closed. Throws [DocumentPickFailure].
  Future<PickedDocument?> pick({
    List<String> extensions = kDocumentExtensions,
    int maxBytes = kMaxDocumentBytes,
  });
}

class FileDocumentPicker implements DocumentPicker {
  const FileDocumentPicker();

  @override
  Future<PickedDocument?> pick({
    List<String> extensions = kDocumentExtensions,
    int maxBytes = kMaxDocumentBytes,
  }) async {
    final PlatformFile? file;
    try {
      file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: extensions,
      );
    } catch (_) {
      throw const DocumentPickFailure(DocumentPickProblem.invalid);
    }
    if (file == null) return null;
    final extension = file.name.split('.').last.toLowerCase();
    if (!extensions.contains(extension)) {
      throw const DocumentPickFailure(DocumentPickProblem.invalid);
    }

    final size = file.lengthSync() ?? await file.length();
    if (size != null && size > maxBytes) {
      throw const DocumentPickFailure(DocumentPickProblem.tooLarge);
    }
    final bytes = await file.readAsBytes();
    if (bytes.length > maxBytes) {
      throw const DocumentPickFailure(DocumentPickProblem.tooLarge);
    }
    return PickedDocument(bytes: bytes, fileName: file.name);
  }
}

final documentPickerProvider = Provider<DocumentPicker>(
  (ref) => const FileDocumentPicker(),
);

/// Picks a document, showing a snack bar when the file can't be used.
Future<PickedDocument?> pickDocument(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  try {
    return await ref.read(documentPickerProvider).pick();
  } on DocumentPickFailure catch (failure) {
    if (context.mounted) {
      showAuthSnackBar(
        context,
        failure.problem == DocumentPickProblem.tooLarge
            ? l10n.sellerFileTooLarge
            : l10n.sellerFileInvalid,
      );
    }
    return null;
  }
}

/// "Authorized person ID": upload button, or the uploaded file with
/// Replace. [errorText] shows under it (missing ID).
class AuthorizedIdUploadTile extends StatelessWidget {
  const AuthorizedIdUploadTile({
    super.key,
    required this.document,
    required this.onPick,
    this.busy = false,
    this.enabled = true,
    this.errorText,
    this.statusLabel,
  });

  final AuthorizedIdDocument? document;
  final VoidCallback onPick;
  final bool busy;
  final bool enabled;
  final String? errorText;

  /// Shown on the file chip instead of "ID uploaded" (Manage profile).
  final String? statusLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uploaded = document;
    final hasError = errorText != null;

    final Widget action;
    if (busy) {
      action = const SizedBox(
        width: 44,
        height: 44,
        child: Padding(
          padding: EdgeInsets.all(10),
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: AppColors.darkTeal,
          ),
        ),
      );
    } else {
      final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      );
      const textStyle = TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
      );
      const key = Key('authorized-id-upload');
      final onPressed = enabled ? onPick : null;

      action = uploaded != null
          ? OutlinedButton.icon(
              key: key,
              onPressed: onPressed,
              icon: const Icon(Icons.sync_rounded, size: 20),
              label: Text(l10n.authorizedIdReplace),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.border, width: 1.4),
                minimumSize: const Size(112, 46),
                shape: shape,
                textStyle: textStyle,
              ),
            )
          : FilledButton.icon(
              key: key,
              onPressed: onPressed,
              icon: const Icon(Icons.upload_rounded, size: 20),
              label: Text(l10n.authorizedIdUpload),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(112, 46),
                shape: shape,
                textStyle: textStyle,
              ),
            );
    }

    final heading = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.lavender,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.badge_outlined,
            color: AppColors.darkPurple,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  text: l10n.authorizedIdLabel,
                  children: const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ],
                ),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.authorizedIdHint,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasError ? AppColors.error : AppColors.border,
              width: 1.4,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              const SizedBox(height: AppSpacing.sm + 4),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (uploaded != null)
                    _FileChip(
                      document: uploaded,
                      status: statusLabel ?? l10n.authorizedIdUploaded,
                    ),
                  action,
                ],
              ),
            ],
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 6),
            child: Text(
              errorText!,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

class _FileChip extends StatelessWidget {
  const _FileChip({required this.document, required this.status});

  final AuthorizedIdDocument document;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
      decoration: BoxDecoration(
        color: AppColors.lavender.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            document.isPdf
                ? Icons.picture_as_pdf_outlined
                : Icons.image_outlined,
            color: AppColors.darkPurple,
            size: 22,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  document.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.darkTeal,
                      size: 13,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        status,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
