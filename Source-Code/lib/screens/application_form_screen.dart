import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../models/gov_service.dart';
import '../services/application_service.dart';
import '../services/auth_service.dart';
import '../widgets/application_form.dart';

class ApplicationFormScreen extends StatelessWidget {
  const ApplicationFormScreen({super.key, required this.service});

  final GovService service;

  Future<void> _handleSubmitted(
    BuildContext context,
    ApplicationFormData data,
  ) async {
    final application = await ApplicationService.instance.submit(
      service: service,
      formData: data,
    );
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Application Submitted'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your application for ${application.serviceTitle} has been saved.',
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Reference Number',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 2),
            SelectableText(
              application.referenceNumber,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );

    if (!context.mounted) return;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final currentUser = AuthService.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: Text('Apply: ${service.title}')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Personal Details', style: textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Enter your details to submit an application for ${service.title}.',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ApplicationForm(
                initialFullName: currentUser?.name,
                initialEmail: currentUser?.email,
                initialPhone: currentUser?.phone,
                submitLabel: 'Submit Application',
                onSubmitted: (data) => _handleSubmitted(context, data),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
