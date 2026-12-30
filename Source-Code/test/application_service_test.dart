import 'package:flutter_test/flutter_test.dart';
import 'package:servora/repositories/service_repository.dart';
import 'package:servora/services/application_service.dart';
import 'package:servora/storage/application_storage.dart';
import 'package:servora/widgets/application_form.dart';

void main() {
  late InMemoryApplicationStorage storage;
  late ApplicationService service;

  setUp(() {
    storage = InMemoryApplicationStorage();
    service = ApplicationService(storage: storage);
  });

  test(
    'submits applications with unique reference numbers and persists them',
    () async {
      final govService = ServiceRepository.services.first;
      const formData = ApplicationFormData(
        fullName: 'Asha Rao',
        dateOfBirth: '1995-08-15',
        email: 'asha@example.com',
        phone: '+91 98765 43210',
        address: '12 MG Road, Bengaluru 560001',
      );

      final first = await service.submit(
        service: govService,
        formData: formData,
      );
      final second = await service.submit(
        service: govService,
        formData: formData,
      );

      expect(first.referenceNumber, startsWith('SRV-'));
      expect(second.referenceNumber, startsWith('SRV-'));
      expect(first.referenceNumber, isNot(equals(second.referenceNumber)));
      expect(first.status, 'Submitted');

      final all = await service.getAllApplications();
      expect(all, hasLength(2));

      final found = await service.findByReferenceNumber(first.referenceNumber);
      expect(found?.applicantName, 'Asha Rao');
      expect(found?.serviceId, govService.id);
    },
  );
}
