import 'package:material_ui/material_ui.dart';

import '../models/gov_service.dart';

abstract final class ServiceRepository {
  static const List<ServiceCategory> categories = [
    ServiceCategory(id: 'all', label: 'All', icon: Icons.apps_rounded),
    ServiceCategory(
      id: 'identity',
      label: 'Identity',
      icon: Icons.badge_outlined,
    ),
    ServiceCategory(
      id: 'civic',
      label: 'Civic',
      icon: Icons.location_city_outlined,
    ),
    ServiceCategory(
      id: 'utilities',
      label: 'Utilities',
      icon: Icons.water_drop_outlined,
    ),
    ServiceCategory(
      id: 'certificates',
      label: 'Certificates',
      icon: Icons.description_outlined,
    ),
    ServiceCategory(
      id: 'transport',
      label: 'Transport',
      icon: Icons.directions_car_outlined,
    ),
  ];

  static const List<GovService> services = [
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
      id: 'address_update',
      title: 'Address Update',
      department: 'Citizen Identity Desk',
      categoryId: 'identity',
      description: 'Update your residential address across official records.',
      processingTime: '3–5 business days',
      icon: Icons.home_work_outlined,
    ),
    GovService(
      id: 'property_tax',
      title: 'Property Tax Payment',
      department: 'Municipal Revenue',
      categoryId: 'civic',
      description: 'View annual tax assessments and pay securely online.',
      processingTime: 'Instant receipt',
      icon: Icons.account_balance_wallet_outlined,
    ),
    GovService(
      id: 'water_connection',
      title: 'Water Connection',
      department: 'Public Utilities',
      categoryId: 'utilities',
      description: 'Request a new domestic water line or manage billing.',
      processingTime: '7–10 business days',
      icon: Icons.water_drop_outlined,
    ),
    GovService(
      id: 'license_renewal',
      title: 'Driver License Renewal',
      department: 'Transport Authority',
      categoryId: 'transport',
      description: 'Renew an expiring driving license and schedule checks.',
      processingTime: '5–7 business days',
      icon: Icons.directions_car_outlined,
    ),
    GovService(
      id: 'income_certificate',
      title: 'Income Certificate',
      department: 'Revenue Department',
      categoryId: 'certificates',
      description: 'Request an official income certificate for verification.',
      processingTime: '4–6 business days',
      icon: Icons.receipt_long_outlined,
    ),
  ];

  static List<GovService> byCategory(String categoryId) {
    if (categoryId == 'all') return services;
    return services.where((s) => s.categoryId == categoryId).toList();
  }
}
