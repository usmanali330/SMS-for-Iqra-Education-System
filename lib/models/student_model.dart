import 'dart:convert';

class StudentModel {
  final int? id;
  final String? studentId;
  final String? admissionNo;
  final String? rollNo;
  final String firstName;
  final String? lastName;
  final String? fatherName;
  final String? motherName;
  final String? gender;
  final String? dateOfBirth;
  final String? bloodGroup;
  final String? phone;
  final String? email;
  final String? address;
  final int? classId;
  final int? sectionId;
  final int? parentId;
  final String? admissionDate;
  final String? feeStatus;
  final int status;
  final String? createdAt;

  StudentModel({
    this.id,
    this.studentId,
    this.admissionNo,
    this.rollNo,
    required this.firstName,
    this.lastName,
    this.fatherName,
    this.motherName,
    this.gender,
    this.dateOfBirth,
    this.bloodGroup,
    this.phone,
    this.email,
    this.address,
    this.classId,
    this.sectionId,
    this.parentId,
    this.admissionDate,
    this.feeStatus,
    this.status = 1,
    this.createdAt,
  });

  StudentModel copyWith({
    int? id,
    String? studentId,
    String? admissionNo,
    String? rollNo,
    String? firstName,
    String? lastName,
    String? fatherName,
    String? motherName,
    String? gender,
    String? dateOfBirth,
    String? bloodGroup,
    String? phone,
    String? email,
    String? address,
    int? classId,
    int? sectionId,
    int? parentId,
    String? admissionDate,
    String? feeStatus,
    int? status,
    String? createdAt,
  }) {
    return StudentModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      admissionNo: admissionNo ?? this.admissionNo,
      rollNo: rollNo ?? this.rollNo,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      fatherName: fatherName ?? this.fatherName,
      motherName: motherName ?? this.motherName,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      classId: classId ?? this.classId,
      sectionId: sectionId ?? this.sectionId,
      parentId: parentId ?? this.parentId,
      admissionDate: admissionDate ?? this.admissionDate,
      feeStatus: feeStatus ?? this.feeStatus,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'admission_no': admissionNo,
      'roll_no': rollNo,
      'first_name': firstName,
      'last_name': lastName,
      'father_name': fatherName,
      'mother_name': motherName,
      'gender': gender,
      'date_of_birth': dateOfBirth,
      'blood_group': bloodGroup,
      'student_phone': phone,
      'student_email': email,
      'address': address,
      'class_id': classId,
      'section_id': sectionId,
      'parent_id': parentId,
      'admission_date': admissionDate,
      'fee_status': feeStatus,
      'status': status,
      'created_at': createdAt,
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      id: map['id'],
      studentId: map['student_id'],
      admissionNo: map['admission_no'],
      rollNo: map['roll_no'],
      firstName: map['first_name'] ?? '',
      lastName: map['last_name'],
      fatherName: map['father_name'],
      motherName: map['mother_name'],
      gender: map['gender'],
      dateOfBirth: map['date_of_birth'],
      bloodGroup: map['blood_group'],
      phone: map['student_phone'] ?? map['phone'],
      email: map['student_email'] ?? map['email'],
      address: map['address'],
      classId: map['class_id'],
      sectionId: map['section_id'],
      parentId: map['parent_id'],
      admissionDate: map['admission_date'],
      feeStatus: map['fee_status'],
      status: map['status'] ?? 1,
      createdAt: map['created_at'],
    );
  }

  String toJson() => json.encode(toMap());

  factory StudentModel.fromJson(String source) => StudentModel.fromMap(json.decode(source));
}
