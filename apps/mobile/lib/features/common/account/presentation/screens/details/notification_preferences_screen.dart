import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../l10n/app_localizations.dart';
import 'account_detail_scaffold.dart';

/// Which notifications the user wants. Saved on the phone until the
/// notification service exists.
class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  // Marketing is opt-in (GDPR), so offers start switched off.
  static const Map<String, bool> _defaults = {
    'notify_orders': true,
    'notify_requests': true,
    'notify_offers': false,
  };

  final Map<String, bool> _values = {..._defaults};
  SharedPreferences? _prefs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      _prefs = prefs;
      for (final key in _defaults.keys) {
        _values[key] = prefs.getBool(key) ?? _defaults[key]!;
      }
    });
  }

  void _set(String key, bool value) {
    setState(() => _values[key] = value);
    _prefs?.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    Widget option(String key, String title, String subtitle) {
      return SwitchListTile(
        value: _values[key]!,
        onChanged: _prefs == null ? null : (value) => _set(key, value),
        activeTrackColor: AppColors.darkTeal,
        title: Text(title, style: AppTypography.navigation),
        subtitle: Text(
          subtitle,
          style: AppTypography.supporting.copyWith(fontSize: 12),
        ),
      );
    }

    return AccountDetailScaffold(
      title: l10n.accountNotificationPrefs,
      children: [
        DetailCard(
          children: [
            option(
              'notify_orders',
              l10n.accountNotifyOrders,
              l10n.accountNotifyOrdersBody,
            ),
            option(
              'notify_requests',
              l10n.accountNotifyRequests,
              l10n.accountNotifyRequestsBody,
            ),
            option(
              'notify_offers',
              l10n.accountNotifyOffers,
              l10n.accountNotifyOffersBody,
            ),
          ],
        ),
      ],
    );
  }
}
