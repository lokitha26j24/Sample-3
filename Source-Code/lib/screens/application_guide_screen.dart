import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../models/gov_service.dart';
import 'application_form_screen.dart';

class ApplicationGuideScreen extends StatefulWidget {
  const ApplicationGuideScreen({super.key, required this.service});

  final GovService service;

  @override
  State<ApplicationGuideScreen> createState() => _ApplicationGuideScreenState();
}

class _ApplicationGuideScreenState extends State<ApplicationGuideScreen> {
  int _currentStep = 0;
  late final List<bool> _eligibilityChecked;
  late final List<bool> _documentsChecked;

  @override
  void initState() {
    super.initState();
    _eligibilityChecked = List<bool>.filled(
      widget.service.eligibility.length,
      false,
    );
    _documentsChecked = List<bool>.filled(
      widget.service.requiredDocuments.length,
      false,
    );
  }

  void _onContinue() {
    if (_currentStep < 2) {
      setState(() => _currentStep += 1);
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ApplicationFormScreen(service: widget.service),
      ),
    );
  }

  void _onCancel() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final service = widget.service;

    return Scaffold(
      appBar: AppBar(title: Text('${service.title} Guide')),
      body: SafeArea(
        child: Stepper(
          currentStep: _currentStep,
          onStepTapped: (index) => setState(() => _currentStep = index),
          onStepContinue: _onContinue,
          onStepCancel: _onCancel,
          controlsBuilder: (context, details) {
            final isLastStep = _currentStep == 2;
            return Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: details.onStepContinue,
                    child: Text(isLastStep ? 'Proceed to Form' : 'Next Step'),
                  ),
                  TextButton(
                    onPressed: details.onStepCancel,
                    child: Text(_currentStep == 0 ? 'Close' : 'Back'),
                  ),
                ],
              ),
            );
          },
          steps: [
            Step(
              title: const Text('Check Eligibility'),
              subtitle: const Text('Confirm you meet the criteria'),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              content: Card(
                child: Column(
                  children: [
                    for (int i = 0; i < service.eligibility.length; i++)
                      CheckboxListTile(
                        value: _eligibilityChecked[i],
                        onChanged: (value) {
                          setState(() {
                            _eligibilityChecked[i] = value ?? false;
                          });
                        },
                        title: Text(
                          service.eligibility[i],
                          style: textTheme.bodyMedium,
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                  ],
                ),
              ),
            ),
            Step(
              title: const Text('Prepare Documents'),
              subtitle: const Text('Gather required documents'),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
              content: Card(
                child: Column(
                  children: [
                    for (int i = 0; i < service.requiredDocuments.length; i++)
                      CheckboxListTile(
                        value: _documentsChecked[i],
                        onChanged: (value) {
                          setState(() {
                            _documentsChecked[i] = value ?? false;
                          });
                        },
                        title: Text(
                          service.requiredDocuments[i],
                          style: textTheme.bodyMedium,
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                  ],
                ),
              ),
            ),
            Step(
              title: const Text('Application Steps'),
              subtitle: Text('Official portal: ${service.officialUrl}'),
              isActive: _currentStep >= 2,
              content: Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      for (
                        int i = 0;
                        i < service.procedureSteps.length;
                        i++
                      ) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${i + 1}',
                                style: textTheme.labelMedium,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm + 2),
                            Expanded(
                              child: Text(
                                service.procedureSteps[i],
                                style: textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                        if (i < service.procedureSteps.length - 1)
                          const SizedBox(height: AppSpacing.sm + 2),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
