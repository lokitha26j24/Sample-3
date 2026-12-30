import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _showComingSoon(BuildContext context, String action) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$action screen will be available soon.')),
      );
  }

  void _openHome(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Servora branding header card
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(
                              color: AppColors.surface.withValues(alpha: 0.28),
                            ),
                          ),
                          child: const Icon(
                            Icons.account_balance_outlined,
                            color: AppColors.surface,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm + 4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppConstants.appName,
                                style: textTheme.headlineSmall?.copyWith(
                                  color: AppColors.surface,
                                ),
                              ),
                              Text(
                                AppConstants.appTagline,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.surface.withValues(
                                    alpha: 0.85,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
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
                        'Digital Citizen Services',
                        style: TextStyle(
                          color: AppColors.surface,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Introduction
              Text(AppConstants.welcomeTitle, style: textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Servora connects you to essential government services in one secure, easy-to-use place. Sign in to continue or create a new citizen account.',
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Highlights
              const _HighlightRow(
                icon: Icons.grid_view_rounded,
                title: 'Explore Services',
                subtitle: 'Find public services quickly by category.',
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              const _HighlightRow(
                icon: Icons.assignment_turned_in_outlined,
                title: 'Track Requests',
                subtitle:
                    'Follow application progress from submission to approval.',
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              const _HighlightRow(
                icon: Icons.verified_user_outlined,
                title: 'Trusted Experience',
                subtitle:
                    'Clear steps, transparent updates, and accessible design.',
              ),
              const SizedBox(height: AppSpacing.xl),

              // Auth Actions
              ElevatedButton(
                onPressed: () => _showComingSoon(context, 'Login'),
                child: const Text('Login'),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RegisterScreen(),
                    ),
                  );
                },
                child: const Text('Register'),
              ),
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                onPressed: () => _openHome(context),
                child: const Text('Continue to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightRow extends StatelessWidget {
  const _HighlightRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: AppSpacing.sm + 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(subtitle, style: textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
