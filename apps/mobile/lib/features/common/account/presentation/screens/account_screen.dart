import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/current_user_provider.dart';
import 'customer_account_screen.dart';
import 'guest_account_screen.dart';
import 'seller_account_screen.dart';
import 'workshop_account_screen.dart';

/// The "Account" tab. The server says what kind of account is signed in;
/// this only picks the matching screen.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return switch (user?.role) {
      null => const GuestAccountScreen(),
      'CUSTOMER' => CustomerAccountScreen(user: user!),
      'SELLER' => SellerAccountScreen(user: user!),
      _ => WorkshopAccountScreen(user: user!),
    };
  }
}
