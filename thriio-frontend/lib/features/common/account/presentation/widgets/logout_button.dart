import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_repository_provider.dart';
import 'account_widgets.dart';

/// Log out, at the bottom of every signed-in Account screen.
class AccountLogoutSection extends ConsumerWidget {
  const AccountLogoutSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
      child: LogoutButton(
        onPressed: () =>
            confirmLogout(context, ref.read(authRepositoryProvider)),
      ),
    );
  }
}
