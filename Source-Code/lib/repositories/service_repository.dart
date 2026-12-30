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
      eligibility: [
        'Resident of India with a valid Aadhaar or enrollment ID.',
        'Active mobile number linked for OTP verification.',
      ],
      requiredDocuments: [
        'Proof of Identity (Passport, PAN, or Voter ID)',
        'Proof of Address (Utility bill, bank statement, or rental agreement)',
      ],
      procedureSteps: [
        'Choose the required Aadhaar service or update type.',
        'Verify your identity using OTP or enrollment number.',
        'Upload supporting documents and submit the request.',
        'Track status using the generated URN reference.',
      ],
      officialUrl: 'https://myaadhaar.uidai.gov.in',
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
      eligibility: [
        'Indian citizens, NRIs, or eligible entities requiring a tax ID.',
        'Valid identity and address verification documents.',
      ],
      requiredDocuments: [
        'Aadhaar Card or Passport for identity proof',
        'Recent passport-size photograph and signature',
        'Proof of Date of Birth',
      ],
      procedureSteps: [
        'Select new PAN application or correction request.',
        'Complete the applicant form with accurate details.',
        'Upload required documents and pay the processing fee.',
        'Download e-PAN or track physical card dispatch.',
      ],
      officialUrl: 'https://www.incometax.gov.in',
    ),
    GovService(
      id: 'voter_id',
      title: 'Voter ID Services',
      department: 'Election Commission',
      categoryId: 'identity',
      description: 'Register as a new voter or request a correction on your electoral card.',
      processingTime: '7–10 business days',
      icon: Icons.how_to_reg_outlined,
      eligibility: [
        'Citizen of India aged 18 years or older on the qualifying date.',
        'Ordinary resident of the constituency where applying.',
      ],
      requiredDocuments: [
        'Proof of Age (Birth Certificate or School Certificate)',
        'Proof of Address (Aadhaar, utility bill, or passport)',
        'Recent passport-size photograph',
      ],
      procedureSteps: [
        'Select Form 6 (new voter) or Form 8 (correction/shifting).',
        'Fill in personal and constituency details.',
        'Upload supporting documents and submit.',
        'Track field verification and download e-EPIC.',
      ],
      officialUrl: 'https://voters.eci.gov.in',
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
      eligibility: [
        'Parents, legal guardians, or adult applicants born in the jurisdiction.',
        'Birth reported through a registered hospital or local registrar.',
      ],
      requiredDocuments: [
        'Hospital birth summary or discharge record',
        'Parents’ identity proofs (Aadhaar or Passport)',
        'Address proof of parents',
      ],
      procedureSteps: [
        'Select new registration or certified copy request.',
        'Enter birth date, place, and parent details.',
        'Attach hospital and identity documents.',
        'Download the digitally signed certificate once approved.',
      ],
      officialUrl: 'https://crsorgi.gov.in',
    ),
    GovService(
      id: 'income_certificate',
      title: 'Income Certificate',
      department: 'Revenue Department',
      categoryId: 'certificates',
      description: 'Request an official income certificate for verification and benefits.',
      processingTime: '4–6 business days',
      icon: Icons.receipt_long_outlined,
      eligibility: [
        'Residents applying for scholarships, subsidies, or welfare schemes.',
        'Annual family income declared accurately for verification.',
      ],
      requiredDocuments: [
        'Identity and address proof',
        'Salary slips, ITR, or self-declaration affidavit',
        'Ration card or family details proof',
      ],
      procedureSteps: [
        'Complete the income declaration form.',
        'Upload income proof and identity documents.',
        'Submit for revenue officer verification.',
        'Download the issued certificate from your portal.',
      ],
      officialUrl: 'https://services.india.gov.in',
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
      eligibility: [
        'Eligible low-income households registered in the state.',
        'Valid bank account linked for Direct Benefit Transfer (DBT).',
      ],
      requiredDocuments: [
        'Income Certificate',
        'Family Ration Card',
        'Bank passbook front page copy',
      ],
      procedureSteps: [
        'Confirm household eligibility criteria.',
        'Fill out family member and bank details.',
        'Submit supporting certificates for verification.',
        'Receive approval notice and DBT disbursement updates.',
      ],
      officialUrl: 'https://services.india.gov.in',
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
      eligibility: [
        'Citizens aged 60 years or above meeting income thresholds.',
        'Not currently receiving another overlapping state pension.',
      ],
      requiredDocuments: [
        'Age proof (Aadhaar, Birth Certificate, or Passport)',
        'Income Certificate',
        'Bank account details for monthly credit',
      ],
      procedureSteps: [
        'Verify age and residency eligibility.',
        'Submit pension enrollment application online.',
        'Complete local verification by the welfare office.',
        'Track monthly pension status after approval.',
      ],
      officialUrl: 'https://nsap.nic.in',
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
      eligibility: [
        'Registered owners of residential or commercial properties.',
        'Valid Property Assessment ID issued by the municipality.',
      ],
      requiredDocuments: [
        'Property Assessment Number',
        'Previous payment receipt (if available)',
      ],
      procedureSteps: [
        'Look up your property using the Assessment ID.',
        'Review the current tax dues and rebate options.',
        'Complete payment via the official municipal portal.',
        'Save the instant payment receipt for your records.',
      ],
      officialUrl: 'https://services.india.gov.in',
    ),
    GovService(
      id: 'water_connection',
      title: 'Water & Utility Connection',
      department: 'Public Utilities',
      categoryId: 'public',
      description: 'Request a new domestic water line or manage municipal utility billing.',
      processingTime: '7–10 business days',
      icon: Icons.water_drop_outlined,
      eligibility: [
        'Property owners or authorized tenants within municipal limits.',
        'Premises compliant with basic plumbing guidelines.',
      ],
      requiredDocuments: [
        'Property ownership proof or rental NOC',
        'Applicant identity proof',
        'Latest property tax receipt',
      ],
      procedureSteps: [
        'Submit a new connection or billing request.',
        'Upload ownership and identity documents.',
        'Schedule site inspection with the utility engineer.',
        'Pay connection fee and confirm activation.',
      ],
      officialUrl: 'https://services.india.gov.in',
    ),
  ];

  static List<GovService> byCategory(String categoryId) {
    if (categoryId == 'all') return services;
    return services.where((s) => s.categoryId == categoryId).toList();
  }
}
