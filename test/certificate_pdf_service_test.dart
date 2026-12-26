import 'package:flutter_test/flutter_test.dart';
import 'package:school_management_system/services/certificate_pdf_service.dart';

void main() {
  test('generates a birth certificate PDF', () async {
    final bytes = await CertificatePdfService.generate(
      type: CertificateType.birth,
      values: const {
        'studentName': 'Student Name',
        'fatherName': 'Parent Name',
        'dobFigures': '01/01/2020',
        'dobWords': 'First January Two Thousand Twenty',
        'dateOfIssue': '01/01/2026',
        'gender': 'Male',
      },
      schoolName: 'Sample School',
      schoolAddress: 'School Address',
    );

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('generates a character certificate PDF', () async {
    final bytes = await CertificatePdfService.generate(
      type: CertificateType.character,
      values: const {
        'studentName': 'Student Name',
        'fatherName': 'Parent Name',
        'gender': 'Female',
      },
      schoolName: 'Sample School',
      schoolAddress: 'School Address',
    );

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('generates an experience certificate PDF', () async {
    final bytes = await CertificatePdfService.generate(
      type: CertificateType.experience,
      values: const {
        'certificateNo': 'EXP-001',
        'dateOfIssue': '01/01/2026',
        'name': 'Staff Name',
        'parentName': 'Parent Name',
        'cnic': '12345-1234567-1',
        'designation': 'Teacher',
        'joiningDate': '01/01/2020',
        'lastWorkingDate': '31/12/2025',
        'totalExperience': '6 years',
        'reasonLeaving': 'Resigned',
        'schoolName': 'Sample School',
      },
      schoolName: 'Sample School',
      schoolAddress: 'School Address',
    );

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
