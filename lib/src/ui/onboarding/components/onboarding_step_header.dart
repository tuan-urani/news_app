import 'package:flutter/material.dart';

import 'package:news/src/utils/app_colors.dart';
import 'package:news/src/utils/app_styles.dart';

class OnboardingStepHeader extends StatelessWidget {
  const OnboardingStepHeader({
    required this.title,
    required this.subtitle,
    super.key,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: AppStyles.headlineLarge(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: AppStyles.bodyLarge(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
