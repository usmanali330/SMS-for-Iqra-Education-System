import 'dart:convert';

class SettingsModel {
  final int? id;
  final String? schoolName;
  final String? schoolAddress;
  final String? schoolPhone;
  final String? schoolEmail;
  final String? principalName;
  final String? logoPath;

  SettingsModel({
    this.id,
    this.schoolName,
    this.schoolAddress,
    this.schoolPhone,
    this.schoolEmail,
    this.principalName,
    this.logoPath,
  });

  SettingsModel copyWith({
    int? id,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    String? schoolEmail,
    String? principalName,
    String? logoPath,
  }) {
    return SettingsModel(
      id: id ?? this.id,
      schoolName: schoolName ?? this.schoolName,
      schoolAddress: schoolAddress ?? this.schoolAddress,
      schoolPhone: schoolPhone ?? this.schoolPhone,
      schoolEmail: schoolEmail ?? this.schoolEmail,
      principalName: principalName ?? this.principalName,
      logoPath: logoPath ?? this.logoPath,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'school_name': schoolName,
      'school_address': schoolAddress,
      'school_phone': schoolPhone,
      'school_email': schoolEmail,
      'principal_name': principalName,
      'logo_path': logoPath,
    };
  }

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      id: map['id'],
      schoolName: map['school_name'],
      schoolAddress: map['school_address'],
      schoolPhone: map['school_phone'],
      schoolEmail: map['school_email'],
      principalName: map['principal_name'],
      logoPath: map['logo_path'],
    );
  }

  String toJson() => json.encode(toMap());

  factory SettingsModel.fromJson(String source) => SettingsModel.fromMap(json.decode(source));
}
