import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../services/auth_service.dart';

class ApplicationFormData {
  const ApplicationFormData({
    required this.fullName,
    required this.dateOfBirth,
    required this.email,
    required this.phone,
    required this.address,
    this.notes,
  });

  final String fullName;
  final String dateOfBirth;
  final String email;
  final String phone;
  final String address;
  final String? notes;
}

/// Reusable application form capturing citizen personal details with validation.
class ApplicationForm extends StatefulWidget {
  const ApplicationForm({
    super.key,
    required this.submitLabel,
    required this.onSubmitted,
    this.initialFullName,
    this.initialEmail,
    this.initialPhone,
  });

  final String submitLabel;
  final ValueChanged<ApplicationFormData> onSubmitted;
  final String? initialFullName;
  final String? initialEmail;
  final String? initialPhone;

  @override
  State<ApplicationForm> createState() => _ApplicationFormState();
}

class _ApplicationFormState extends State<ApplicationForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  final _dobController = TextEditingController();
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialFullName ?? '');
    _emailController = TextEditingController(text: widget.initialEmail ?? '');
    _phoneController = TextEditingController(text: widget.initialPhone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String? _validateDob(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your date of birth.';
    final dobPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!dobPattern.hasMatch(trimmed)) {
      return 'Use YYYY-MM-DD format (e.g., 1995-08-15).';
    }
    return null;
  }

  String? _validateAddress(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your residential address.';
    if (trimmed.length < 10) {
      return 'Address must be at least 10 characters.';
    }
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final notes = _notesController.text.trim();
    widget.onSubmitted(
      ApplicationFormData(
        fullName: _nameController.text.trim(),
        dateOfBirth: _dobController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        notes: notes.isEmpty ? null : notes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'Enter your full legal name',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: AuthService.validateName,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _dobController,
            keyboardType: TextInputType.datetime,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Date of Birth',
              hintText: 'YYYY-MM-DD',
              prefixIcon: Icon(Icons.cake_outlined),
            ),
            validator: _validateDob,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              hintText: 'name@example.com',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: AuthService.validateEmail,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: '+91 98765 43210',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
            validator: AuthService.validatePhone,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _addressController,
            maxLines: 3,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Residential Address',
              hintText: 'House no., street, city, postal code',
              prefixIcon: Icon(Icons.home_outlined),
              alignLabelWithHint: true,
            ),
            validator: _validateAddress,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _notesController,
            maxLines: 2,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Additional Notes (Optional)',
              hintText: 'Any reference number or remarks',
              prefixIcon: Icon(Icons.notes_outlined),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton(onPressed: _submit, child: Text(widget.submitLabel)),
        ],
      ),
    );
  }
}
