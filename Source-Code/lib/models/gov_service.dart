import 'package:material_ui/material_ui.dart';

class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;
}

class GovService {
  const GovService({
    required this.id,
    required this.title,
    required this.department,
    required this.categoryId,
    required this.description,
    required this.processingTime,
    required this.icon,
    required this.eligibility,
    required this.requiredDocuments,
    required this.procedureSteps,
    required this.officialUrl,
  });

  final String id;
  final String title;
  final String department;
  final String categoryId;
  final String description;
  final String processingTime;
  final IconData icon;
  final List<String> eligibility;
  final List<String> requiredDocuments;
  final List<String> procedureSteps;
  final String officialUrl;
}
