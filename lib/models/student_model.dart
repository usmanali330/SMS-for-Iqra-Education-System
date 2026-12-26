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
  final String? motherNic;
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
  final int? familyId;
  final String? session;
  final String? classAppliedFor;
  final String? admissionType;
  final String? photoPath;
  final String? fatherMobile;
  final String? motherMobile;
  final String? motherOccupation;
  final String? guardianRelationship;
  final String? emergencyContact;
  final String? permanentAddress;
  final String? province;
  final String? previousSchool;
  final String? previousClass;
  final String? schoolLeavingCertificate;
  final String? allergies;
  final String? medicalConditions;
  final bool allergiesPresent;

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
    this.motherNic,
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
    this.familyId,
    this.session,
    this.classAppliedFor,
    this.admissionType,
    this.photoPath,
    this.fatherMobile,
    this.motherMobile,
    this.motherOccupation,
    this.guardianRelationship,
    this.emergencyContact,
    this.permanentAddress,
    this.province,
    this.previousSchool,
    this.previousClass,
    this.schoolLeavingCertificate,
    this.allergies,
    this.medicalConditions,
    this.allergiesPresent = false,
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
    String? motherNic,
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
    int? familyId,
    String? session,
    String? classAppliedFor,
    String? admissionType,
    String? photoPath,
    String? fatherMobile,
    String? motherMobile,
    String? motherOccupation,
    String? guardianRelationship,
    String? emergencyContact,
    String? permanentAddress,
    String? province,
    String? previousSchool,
    String? previousClass,
    String? schoolLeavingCertificate,
    String? allergies,
    String? medicalConditions,
    bool? allergiesPresent,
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
      motherNic: motherNic ?? this.motherNic,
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
      familyId: familyId ?? this.familyId,
      session: session ?? this.session,
      classAppliedFor: classAppliedFor ?? this.classAppliedFor,
      admissionType: admissionType ?? this.admissionType,
      photoPath: photoPath ?? this.photoPath,
      fatherMobile: fatherMobile ?? this.fatherMobile,
      motherMobile: motherMobile ?? this.motherMobile,
      motherOccupation: motherOccupation ?? this.motherOccupation,
      guardianRelationship: guardianRelationship ?? this.guardianRelationship,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      permanentAddress: permanentAddress ?? this.permanentAddress,
      province: province ?? this.province,
      previousSchool: previousSchool ?? this.previousSchool,
      previousClass: previousClass ?? this.previousClass,
      schoolLeavingCertificate:
          schoolLeavingCertificate ?? this.schoolLeavingCertificate,
      allergies: allergies ?? this.allergies,
      medicalConditions: medicalConditions ?? this.medicalConditions,
      allergiesPresent: allergiesPresent ?? this.allergiesPresent,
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
      'mother_nic': motherNic,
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
      'status': status,
      'created_at': createdAt,
      'family_id': familyId,
      'session': session,
      'class_applied_for': classAppliedFor,
      'admission_type': admissionType,
      'photo_path': photoPath,
      'father_mobile': fatherMobile,
      'mother_mobile': motherMobile,
      'mother_occupation': motherOccupation,
      'guardian_relationship': guardianRelationship,
      'emergency_contact': emergencyContact,
      'permanent_address': permanentAddress,
      'province': province,
      'previous_school': previousSchool,
      'previous_class': previousClass,
      'school_leaving_certificate': schoolLeavingCertificate,
      'allergies': allergies,
      'medical_conditions': medicalConditions,
      'allergies_present': allergiesPresent ? 1 : 0,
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
      mobileNo: map['mobile_no'],
      formB: map['student_form_b'],
      studentCast: map['student_cast'],
      religion: map['religion'],
      nationality: map['nationality'],
      whatsappNo: map['whatsapp_no'],
      guardianName: map['guardian_name'],
      fatherAliveStatus: map['father_alive_status'],
      fatherOccupation: map['father_occupation'],
      fatherNic: map['father_nic'],
      motherNic: map['mother_nic'],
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
      familyId: map['family_id'],
      session: map['session'],
      classAppliedFor: map['class_applied_for'],
      admissionType: map['admission_type'],
      photoPath: map['photo_path'],
      fatherMobile: map['father_mobile'],
      motherMobile: map['mother_mobile'],
      motherOccupation: map['mother_occupation'],
      guardianRelationship: map['guardian_relationship'],
      emergencyContact: map['emergency_contact'],
      permanentAddress: map['permanent_address'],
      province: map['province'],
      previousSchool: map['previous_school'],
      previousClass: map['previous_class'],
      schoolLeavingCertificate: map['school_leaving_certificate'],
      allergies: map['allergies'],
      medicalConditions: map['medical_conditions'],
      allergiesPresent: (map['allergies_present'] as int? ?? 0) == 1,
    );
  }

  String toJson() => json.encode(toMap());

  factory StudentModel.fromJson(String source) =>
      StudentModel.fromMap(json.decode(source));
}
