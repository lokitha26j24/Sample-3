import 'package:material_ui/material_ui.dart';

import '../models/gov_service.dart';

abstract final class ServiceRepository {
  static const List<ServiceCategory> categories = [
    ServiceCategory(id: 'all', label: 'All', icon: Icons.apps_rounded),
    ServiceCategory(
      id: 'identity',
      label: 'Identity Services',
      icon: Icons.badge_outlined,
    ),
    ServiceCategory(
      id: 'certificates',
      label: 'Certificates',
      icon: Icons.description_outlined,
    ),
    ServiceCategory(
      id: 'welfare',
      label: 'Welfare Schemes',
      icon: Icons.volunteer_activism_outlined,
    ),
    ServiceCategory(
      id: 'public',
      label: 'Public Services',
      icon: Icons.account_balance_outlined,
    ),
  ];

  static const List<GovService> services = [
    // Identity Services
    GovService(
      id: 'aadhaar_services',
      title: 'Aadhaar Services',
      department: 'UIDAI Citizen Desk',
      categoryId: 'identity',
      description:
          'Update address, download e-Aadhaar, or check enrollment status.',
      processingTime: '3–5 business days',
      icon: Icons.fingerprint_outlined,
    ),
    GovService(
      id: 'pan_services',
      title: 'PAN Card Services',
      department: 'Income Tax Department',
      categoryId: 'identity',
      description:
          'Apply for a new PAN card, request corrections, or download e-PAN.',
      processingTime: '5–7 business days',
      icon: Icons.credit_card_outlined,
    ),
    GovService(
      id: 'voter_id',
      title: 'Voter ID Services',
      department: 'Election Commission',
      categoryId: 'identity',
      description: 'Register as a new voter or request a correction on your electoral card.',
      processingTime: '7–10 business days',
      icon: Icons.how_to_reg_outlined,
    ),

    // Certificates
    GovService(
      id: 'birth_certificate',
      title: 'Birth Certificate',
      department: 'Civil Registration',
      categoryId: 'certificates',
      description: 'Apply for a certified copy or register a new birth record.',
      processingTime: '5–7 business days',
      icon: Icons.article_outlined,
    ),
    GovService(
      id: 'income_certificate',
      title: 'Income Certificate',
      department: 'Revenue Department',
      categoryId: 'certificates',
      description: 'Request an official income certificate for verification and benefits.',
      processingTime: '4–6 business days',
      icon: Icons.receipt_long_outlined,
    ),

    // Welfare Schemes
    GovService(
      id: 'family_welfare',
      title: 'Family Support Grant',
      department: 'Social Welfare Department',
      categoryId: 'welfare',
      description: 'Apply for financial assistance and essential support programs for eligible families.',
      processingTime: '10–14 business days',
      icon: Icons.volunteer_activism_outlined,
    ),
    GovService(
      id: 'senior_pension',
      title: 'Senior Citizen Pension',
      department: 'Social Security Board',
      categoryId: 'welfare',
      description:
          'Enroll in the monthly pension scheme for eligible senior citizens.',
      processingTime: '14–21 business days',
      icon: Icons.elderly_outlined,
    ),

    // Public Services
    GovService(
      id: 'property_tax',
      title: 'Property Tax Payment',
      department: 'Municipal Revenue',
      categoryId: 'public',
      description: 'View annual tax assessments and pay securely online.',
      processingTime: 'Instant receipt',
      icon: Icons.account_balance_wallet_outlined,
    ),
    GovService(
      id: 'water_connection',
      title: 'Water & Utility Connection',
      department: 'Public Utilities',
      categoryId: 'public',
      description: 'Request a new domestic water line or manage municipal utility billing.',
      processingTime: '7–10 business days',
      icon: Icons.water_drop_outlined,
    ),
  ];

  static List<GovService> byCategory(String categoryId) {
    if (categoryId == 'all') return services;
    return services.where((s) => s.categoryId == categoryId).toList();
  }
}
