import 'dart:convert';

class SettingsModel {
  final int? id;
  final String? schoolName;
  final String? schoolAddress;
  final String? schoolPhone;
  final String? schoolEmail;
  final String? schoolWebsite;
  final String? principalName;
  final String? schoolMotto;
  final String? registrationNo;
  final String? academicSession;
  final String? logoPath;
  final String? stampPath;
  final int? examPassPercentage;
  final Map<String, dynamic> configuration;

  SettingsModel({
    this.id,
    this.schoolName,
    this.schoolAddress,
    this.schoolPhone,
    this.schoolEmail,
    this.schoolWebsite,
    this.principalName,
    this.schoolMotto,
    this.registrationNo,
    this.academicSession,
    this.logoPath,
    this.stampPath,
    this.examPassPercentage,
    this.configuration = const {},
  });

  SettingsModel copyWith({
    int? id,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    String? schoolEmail,
    String? schoolWebsite,
    String? principalName,
    String? schoolMotto,
    String? registrationNo,
    String? academicSession,
    String? logoPath,
    String? stampPath,
    int? examPassPercentage,
    Map<String, dynamic>? configuration,
  }) {
    return SettingsModel(
      id: id ?? this.id,
      schoolName: schoolName ?? this.schoolName,
      schoolAddress: schoolAddress ?? this.schoolAddress,
      schoolPhone: schoolPhone ?? this.schoolPhone,
      schoolEmail: schoolEmail ?? this.schoolEmail,
      schoolWebsite: schoolWebsite ?? this.schoolWebsite,
      principalName: principalName ?? this.principalName,
      schoolMotto: schoolMotto ?? this.schoolMotto,
      registrationNo: registrationNo ?? this.registrationNo,
      academicSession: academicSession ?? this.academicSession,
      logoPath: logoPath ?? this.logoPath,
      stampPath: stampPath ?? this.stampPath,
      examPassPercentage: examPassPercentage ?? this.examPassPercentage,
      configuration: configuration ?? this.configuration,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'school_name': schoolName,
      'school_address': schoolAddress,
      'school_phone': schoolPhone,
      'school_email': schoolEmail,
      'school_website': schoolWebsite,
      'principal_name': principalName,
      'school_motto': schoolMotto,
      'registration_no': registrationNo,
      'academic_session': academicSession,
      'logo_path': logoPath,
      'stamp_path': stampPath,
      'exam_pass_percentage': examPassPercentage,
      'configuration_json': json.encode(configuration),
    };
  }

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      id: map['id'],
      schoolName: map['school_name'],
      schoolAddress: map['school_address'],
      schoolPhone: map['school_phone'],
      schoolEmail: map['school_email'],
      schoolWebsite: map['school_website'],
      principalName: map['principal_name'],
      schoolMotto: map['school_motto'],
      registrationNo: map['registration_no'],
      academicSession: map['academic_session'],
      logoPath: map['logo_path'],
      stampPath: map['stamp_path'],
      examPassPercentage: map['exam_pass_percentage'],
      configuration: _decodeConfiguration(map['configuration_json']),
    );
  }

  String toJson() => json.encode(toMap());

  factory SettingsModel.fromJson(String source) =>
      SettingsModel.fromMap(json.decode(source));
}

Map<String, dynamic> _decodeConfiguration(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is String && value.isNotEmpty) {
    try {
      final decoded = json.decode(value);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Ignore malformed optional settings and keep existing columns usable.
    }
  }
  return const {};
}
