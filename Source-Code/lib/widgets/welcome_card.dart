import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';

class WelcomeCard extends StatelessWidget {
  const WelcomeCard({super.key, this.userName});

  final String? userName;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final displayName = (userName?.trim().isNotEmpty ?? false)
        ? userName!.trim()
        : 'Citizen';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm + 4,
              vertical: AppSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: const Text(
              'Digital Citizen Portal',
              style: TextStyle(
                color: AppColors.surface,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Welcome back, $displayName',
            style: textTheme.headlineSmall?.copyWith(color: AppColors.surface),
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          Text(
            'Access essential public services, submit requests, and track updates from one place.',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.surface.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }
}
