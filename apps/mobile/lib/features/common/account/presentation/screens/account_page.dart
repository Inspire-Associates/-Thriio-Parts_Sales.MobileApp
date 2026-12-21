import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../widgets/account_hero.dart';

/// Shared layout of every Account screen: photo header, then sections.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key, required this.header, required this.children});

  final Widget header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              AccountHero(child: header),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
