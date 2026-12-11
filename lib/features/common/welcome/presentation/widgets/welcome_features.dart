import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';

class WelcomeFeatures extends StatelessWidget {
  const WelcomeFeatures({super.key, required this.isFrench});

  final bool isFrench;

  @override
  Widget build(BuildContext context) {
    final features = [
      _FeatureData(
        icon: Icons.memory_rounded,
        title: isFrench ? 'Identification\npar IA' : 'AI Part\nIdentification',
        isAI: true,
      ),

      _FeatureData(
        icon: Icons.verified_user_outlined,
        title: isFrench ? 'Vendeurs\nvérifiés' : 'Verified\nSellers',
      ),

      _FeatureData(
        icon: Icons.inventory_2_outlined,
        title: isFrench ? 'Large\nsélection' : 'Wide\nSelection',
      ),

      _FeatureData(
        icon: Icons.local_shipping_outlined,
        title: isFrench ? 'Livraison\nfiable' : 'Reliable\nDelivery',
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),

      decoration: BoxDecoration(
        color: AppColors.white,

        borderRadius: BorderRadius.circular(22),

        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),

            blurRadius: 18,

            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool useTwoColumns =
              constraints.maxWidth < 280 ||
              MediaQuery.textScalerOf(context).scale(1) > 1.4;

          if (useTwoColumns) {
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _FeatureItem(feature: features[0])),

                    Expanded(child: _FeatureItem(feature: features[1])),
                  ],
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(child: _FeatureItem(feature: features[2])),

                    Expanded(child: _FeatureItem(feature: features[3])),
                  ],
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              for (int index = 0; index < features.length; index++) ...[
                Expanded(child: _FeatureItem(feature: features[index])),

                if (index < features.length - 1)
                  Container(
                    width: 1,
                    height: 60,
                    margin: const EdgeInsets.only(top: 6),
                    color: AppColors.border,
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _FeatureData {
  const _FeatureData({
    required this.icon,
    required this.title,
    this.isAI = false,
  });

  final IconData icon;
  final String title;
  final bool isAI;
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({required this.feature});

  final _FeatureData feature;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,

      children: [
        Container(
          height: 44,
          width: 44,

          decoration: BoxDecoration(
            color: AppColors.white,

            borderRadius: BorderRadius.circular(12),

            boxShadow: [
              BoxShadow(
                color: AppColors.secondary.withValues(alpha: 0.10),

                blurRadius: 8,

                offset: const Offset(0, 3),
              ),
            ],
          ),

          child: Stack(
            alignment: Alignment.center,

            children: [
              Icon(feature.icon, color: AppColors.darkPurple, size: 31),

              if (feature.isAI)
                const Positioned(
                  child: Text(
                    'AI',
                    style: TextStyle(
                      color: AppColors.darkPurple,
                      backgroundColor: AppColors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),

          child: Text(
            feature.title,

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}
