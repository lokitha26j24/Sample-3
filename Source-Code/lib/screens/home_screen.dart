import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../services/auth_service.dart';
import '../widgets/app_section_header.dart';
import '../widgets/welcome_card.dart';
import 'welcome_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await AuthService.instance.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: const Icon(
                Icons.account_balance_outlined,
                color: AppColors.surface,
                size: 18,
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            const Text(AppConstants.appName),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              WelcomeCard(),
              SizedBox(height: AppSpacing.lg),
              AppSectionHeader(
                title: 'Project Setup',
                subtitle: 'Everything is organized and ready to build on.',
              ),
              SizedBox(height: AppSpacing.sm + 4),
              _SetupTile(
                icon: Icons.folder_copy_outlined,
                iconColor: AppColors.primary,
                iconBackground: AppColors.primaryContainer,
                title: 'Organized Structure',
                subtitle: 'Screens, models, services, providers, repositories, storage, and widgets.',
              ),
              SizedBox(height: AppSpacing.sm + 4),
              _SetupTile(
                icon: Icons.android_rounded,
                iconColor: AppColors.secondary,
                iconBackground: AppColors.secondaryContainer,
                title: 'Android Configuration',
                subtitle: 'Configured with package com.servora.app and Servora app label.',
              ),
              SizedBox(height: AppSpacing.sm + 4),
              _SetupTile(
                icon: Icons.home_outlined,
                iconColor: AppColors.primary,
                iconBackground: AppColors.primaryContainer,
                title: 'Home Screen Ready',
                subtitle: 'Clean baseline screen ready to expand with your next prompt.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetupTile extends StatelessWidget {
  const _SetupTile({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: AppSpacing.sm + 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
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
