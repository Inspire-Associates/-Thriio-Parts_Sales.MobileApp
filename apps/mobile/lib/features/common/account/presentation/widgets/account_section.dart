import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';

/// One entry of an account section.
class AccountItem {
  const AccountItem(
    this.icon,
    this.label,
    this.onTap, {
    this.subtitle,
    this.tag,
  });

  final IconData icon;
  final String label;
  final String? subtitle;

  /// A small amber label next to the title, for something to do.
  final String? tag;
  final VoidCallback onTap;
}

/// The tinted rounded square behind every icon on the Account screens.
class AccountIconTile extends StatelessWidget {
  const AccountIconTile({
    super.key,
    required this.icon,
    this.background = AppColors.mint,
    this.foreground = AppColors.darkTeal,
    this.size = 44,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, size: 24, color: foreground),
    );
  }
}

/// A white card with an optional heading, holding shortcuts or menu rows.
class AccountSection extends StatelessWidget {
  const AccountSection({
    super.key,
    required this.title,
    required this.child,
    this.onViewAll,
  });

  /// Icon tiles with labels underneath.
  AccountSection.shortcuts({
    super.key,
    required this.title,
    required List<AccountItem> items,
    this.onViewAll,
    Color tint = AppColors.mint,
    Color iconColor = AppColors.darkTeal,
  }) : child = _Shortcuts(items, tint, iconColor);

  /// Full-width rows with an arrow.
  AccountSection.menu({
    super.key,
    required this.title,
    required List<AccountItem> items,
  }) : onViewAll = null,
       child = _Menu(items);

  final String title;
  final Widget child;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            side: const BorderSide(color: Color(0xFFEEF1F6)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: AppTypography.sectionHeading.copyWith(
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        if (onViewAll != null)
                          TextButton(
                            onPressed: onViewAll,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.darkTeal,
                              minimumSize: const Size(48, 48),
                              textStyle: AppTypography.button.copyWith(
                                fontSize: 14,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(AppLocalizations.of(context).homeViewAll),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts(this.items, this.tint, this.iconColor);

  final List<AccountItem> items;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // With large text, wrap onto more rows instead of squeezing labels.
          final large = MediaQuery.textScalerOf(context).scale(1) > 1.2;
          final columns = large ? 3 : items.length;
          final width = constraints.maxWidth / columns;

          return Wrap(
            children: [
              for (final item in items)
                SizedBox(
                  width: width,
                  child: InkWell(
                    onTap: item.onTap,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 1,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          AccountIconTile(
                            icon: item.icon,
                            background: tint,
                            foreground: iconColor,
                            size: 48,
                          ),
                          const SizedBox(height: 7),
                          Text(
                            item.label,
                            textAlign: TextAlign.center,
                            style: AppTypography.navigation.copyWith(
                              fontSize: 11.5,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu(this.items);

  final List<AccountItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (index, item) in items.indexed) ...[
          if (index > 0)
            const Divider(
              height: 1,
              indent: 72,
              endIndent: 16,
              color: AppColors.border,
            ),
          ListTile(
            onTap: item.onTap,
            minTileHeight: 58,
            horizontalTitleGap: 12,
            contentPadding: const EdgeInsets.only(left: 16, right: 12),
            leading: AccountIconTile(icon: item.icon, size: 42),
            title: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  item.label,
                  style: AppTypography.navigation.copyWith(fontSize: 15),
                ),
                if (item.tag case final tag?)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4E0),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.warning),
                    ),
                    child: Text(
                      tag,
                      style: AppTypography.navigation.copyWith(
                        fontSize: 11,
                        color: const Color(0xFF92400E),
                      ),
                    ),
                  ),
              ],
            ),
            subtitle: item.subtitle == null
                ? null
                : Text(
                    item.subtitle!,
                    style: AppTypography.supporting.copyWith(fontSize: 12),
                  ),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
