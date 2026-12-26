import 'package:flutter_test/flutter_test.dart';
import 'package:school_management_system/services/admission_form_pdf_service.dart';

void main() {
  test('generates a sectioned A4 admission form PDF', () async {
    final bytes = await AdmissionFormPdfService.generate(
      values: const {
        'Student Name': 'Sample Student',
        'Present Address': 'Main Street',
        'Father Mobile': '03001234567',
        'Admission Type': 'Old Admission',
      },
      sections: const {
        'Student Profile': ['Student Name', 'Admission Type'],
        'Parents and Guardian': ['Father Mobile'],
        'Address': ['Present Address'],
      },
      schoolName: 'Sample School',
      schoolAddress: 'School Address',
    );

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
