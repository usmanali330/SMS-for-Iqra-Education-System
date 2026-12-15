import 'package:flutter_test/flutter_test.dart';
import 'package:school_management_system/models/models.dart';
import 'package:school_management_system/services/settings_service.dart';

void main() {
  test('central settings service publishes school setting changes', () {
    final service = SettingsService();
    SchoolSettings? published;
    void listener(SchoolSettings settings) => published = settings;

    service.addListener(listener);
    final settings = SchoolSettings(
      id: '1',
      schoolName: 'Audit School',
      schoolAddress: 'Main Campus',
      schoolPhone: '1234567',
      schoolEmail: 'office@audit.school',
      schoolWebsite: 'https://audit.school',
      principalName: 'Principal',
      schoolMotto: 'Learn and lead',
      registrationNo: 'REG-1',
      academicSession: '2026-2027',
      examPassPercentage: 40,
      configuration: const {
        'currency_code': 'USD',
        'currency_symbol': r'$',
        'setup_complete': true,
        'document_school_name': 'Audit Documents',
      },
    );

    service.setCurrentSettings(settings);

    expect(service.schoolName, 'Audit School');
    expect(service.academicSession, '2026-2027');
    expect(service.currencyCode, 'USD');
    expect(service.documentSchoolName, 'Audit Documents');
    expect(service.formatCurrency(100), contains('100'));
    expect(published, same(settings));
    expect(settings.toJson().containsKey('logo_bytes'), isFalse);
    expect(settings.toJson().containsKey('stamp_bytes'), isFalse);
    expect(
      SchoolSettings.fromJson(settings.toJson()).configuration,
      settings.configuration,
    );

    service.removeListener(listener);
    service.clear();
  });
}
