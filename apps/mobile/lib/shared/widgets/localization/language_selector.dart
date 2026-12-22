import 'package:flutter/material.dart';

import '../../../core/localization/app_language_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key, this.compact = false});

  /// Smaller pill for tight spaces such as the Home header: no arrow and
  /// less padding, but still a 46px-tall touch target.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final controller = AppLanguageController.instance;

    return ListenableBuilder(
      listenable: controller,

      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.border, width: 1.4),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),

          child: PopupMenuButton<String>(
            initialValue: controller.languageCode,

            tooltip: AppLocalizations.of(context).languageSelectTooltip,

            color: AppColors.white,

            surfaceTintColor: AppColors.white,

            elevation: 5,

            position: PopupMenuPosition.under,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),

            onSelected: (String languageCode) async {
              await controller.changeLanguage(languageCode);
            },

            itemBuilder: (context) => [
              _buildLanguageItem(
                code: 'en',
                flag: '🇬🇧',
                name: 'English',
                selected: controller.languageCode == 'en',
              ),

              _buildLanguageItem(
                code: 'fr',
                flag: '🇫🇷',
                name: 'Français',
                selected: controller.languageCode == 'fr',
              ),
            ],

            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 14,
                vertical: 11,
              ),

              child: Row(
                mainAxisSize: MainAxisSize.min,

                children: [
                  const Icon(
                    Icons.language_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),

                  SizedBox(width: compact ? 5 : 8),

                  Text(
                    controller.languageCode.toUpperCase(),

                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),

                  if (!compact) ...[
                    const SizedBox(width: 4),

                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  PopupMenuItem<String> _buildLanguageItem({
    required String code,
    required String flag,
    required String name,
    required bool selected,
  }) {
    return PopupMenuItem<String>(
      value: code,

      child: Row(
        children: [
          Text(flag, style: const TextStyle(fontSize: 22)),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              name,
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),

          if (selected)
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.accent,
              size: 20,
            ),
        ],
      ),
    );
  }
}
