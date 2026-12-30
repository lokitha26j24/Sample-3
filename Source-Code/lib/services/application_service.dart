import 'dart:math';

import '../models/gov_service.dart';
import '../models/service_application.dart';
import '../storage/application_storage.dart';
import '../widgets/application_form.dart';

/// Handles application submission, unique reference number generation, and
/// local database persistence.
class ApplicationService {
  ApplicationService({ApplicationStorage? storage})
    : _storage = storage ?? SqliteApplicationStorage();

  /// Shared application-wide instance backed by SQLite storage.
  static ApplicationService instance = ApplicationService();

  final ApplicationStorage _storage;

  static String generateReferenceNumber({DateTime? now, Random? random}) {
    final date = now ?? DateTime.now();
    final rng = random ?? Random.secure();
    final datePart =
        '${date.year.toString().padLeft(4, '0')}'
        '${date.month.toString().padLeft(2, '0')}'
        '${date.day.toString().padLeft(2, '0')}';
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final suffix = List.generate(
      6,
      (_) => chars[rng.nextInt(chars.length)],
    ).join();
    return 'SRV-$datePart-$suffix';
  }

  Future<ServiceApplication> submit({
    required GovService service,
    required ApplicationFormData formData,
  }) async {
    final now = DateTime.now();
    String referenceNumber = generateReferenceNumber(now: now);

    // Ensure uniqueness against existing local records.
    while (await _storage.findByReferenceNumber(referenceNumber) != null) {
      referenceNumber = generateReferenceNumber(now: now);
    }

    final application = ServiceApplication(
      referenceNumber: referenceNumber,
      serviceId: service.id,
      serviceTitle: service.title,
      applicantName: formData.fullName,
      dateOfBirth: formData.dateOfBirth,
      email: formData.email,
      phone: formData.phone,
      address: formData.address,
      notes: formData.notes,
      status: 'Submitted',
      submittedAt: now.millisecondsSinceEpoch,
    );

    await _storage.insertApplication(application);
    return application;
  }

  Future<List<ServiceApplication>> getAllApplications() {
    return _storage.getAllApplications();
  }

  Future<ServiceApplication?> findByReferenceNumber(String referenceNumber) {
    return _storage.findByReferenceNumber(referenceNumber);
  }
}
