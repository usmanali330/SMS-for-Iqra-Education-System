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
  final String? dateOfBirthWords;
  final String? bloodGroup;
  final String? email;
  final String? mobileNo;
  final String? formB;
  final String? studentCast;
  final String? religion;
  final String? nationality;
  final String? whatsappNo;
  final String? guardianName;
  final String? fatherAliveStatus;
  final String? fatherOccupation;
  final String? fatherNic;
  final int? dependentsCount;
  final String? mohalla;
  final String? village;
  final String? postOffice;
  final String? tehsil;
  final String? district;
  final String? zipCode;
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
    this.dateOfBirthWords,
    this.bloodGroup,
    this.email,
    this.mobileNo,
    this.formB,
    this.studentCast,
    this.religion,
    this.nationality,
    this.whatsappNo,
    this.guardianName,
    this.fatherAliveStatus,
    this.fatherOccupation,
    this.fatherNic,
    this.dependentsCount,
    this.mohalla,
    this.village,
    this.postOffice,
    this.tehsil,
    this.district,
    this.zipCode,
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
    String? dateOfBirthWords,
    String? bloodGroup,
    String? email,
    String? mobileNo,
    String? formB,
    String? studentCast,
    String? religion,
    String? nationality,
    String? whatsappNo,
    String? guardianName,
    String? fatherAliveStatus,
    String? fatherOccupation,
    String? fatherNic,
    int? dependentsCount,
    String? mohalla,
    String? village,
    String? postOffice,
    String? tehsil,
    String? district,
    String? zipCode,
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
      dateOfBirthWords: dateOfBirthWords ?? this.dateOfBirthWords,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      email: email ?? this.email,
      mobileNo: mobileNo ?? this.mobileNo,
      formB: formB ?? this.formB,
      studentCast: studentCast ?? this.studentCast,
      religion: religion ?? this.religion,
      nationality: nationality ?? this.nationality,
      whatsappNo: whatsappNo ?? this.whatsappNo,
      guardianName: guardianName ?? this.guardianName,
      fatherAliveStatus: fatherAliveStatus ?? this.fatherAliveStatus,
      fatherOccupation: fatherOccupation ?? this.fatherOccupation,
      fatherNic: fatherNic ?? this.fatherNic,
      dependentsCount: dependentsCount ?? this.dependentsCount,
      mohalla: mohalla ?? this.mohalla,
      village: village ?? this.village,
      postOffice: postOffice ?? this.postOffice,
      tehsil: tehsil ?? this.tehsil,
      district: district ?? this.district,
      zipCode: zipCode ?? this.zipCode,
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
      'date_of_birth_words': dateOfBirthWords,
      'blood_group': bloodGroup,
      'student_email': email,
      'mobile_no': mobileNo,
      'student_form_b': formB,
      'student_cast': studentCast,
      'religion': religion,
      'nationality': nationality,
      'whatsapp_no': whatsappNo,
      'guardian_name': guardianName,
      'father_alive_status': fatherAliveStatus,
      'father_occupation': fatherOccupation,
      'father_nic': fatherNic,
      'dependents_count': dependentsCount,
      'mohalla': mohalla,
      'village': village,
      'post_office': postOffice,
      'tehsil': tehsil,
      'district': district,
      'zip_code': zipCode,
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
      dateOfBirthWords: map['date_of_birth_words'],
      bloodGroup: map['blood_group'],
      email: map['student_email'] ?? map['email'],
      mobileNo: map['mobile_no'] ?? map['student_phone'],
      formB: map['student_form_b'],
      studentCast: map['student_cast'],
      religion: map['religion'],
      nationality: map['nationality'],
      whatsappNo: map['whatsapp_no'],
      guardianName: map['guardian_name'],
      fatherAliveStatus: map['father_alive_status'],
      fatherOccupation: map['father_occupation'],
      fatherNic: map['father_nic'],
      dependentsCount: map['dependents_count'],
      mohalla: map['mohalla'],
      village: map['village'],
      postOffice: map['post_office'],
      tehsil: map['tehsil'],
      district: map['district'],
      zipCode: map['zip_code'],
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
