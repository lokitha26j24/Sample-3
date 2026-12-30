class ServiceApplication {
  const ServiceApplication({
    required this.referenceNumber,
    required this.serviceId,
    required this.serviceTitle,
    required this.applicantName,
    required this.dateOfBirth,
    required this.email,
    required this.phone,
    required this.address,
    required this.status,
    required this.submittedAt,
    this.notes,
  });

  final String referenceNumber;
  final String serviceId;
  final String serviceTitle;
  final String applicantName;
  final String dateOfBirth;
  final String email;
  final String phone;
  final String address;
  final String status;
  final int submittedAt;
  final String? notes;
}
