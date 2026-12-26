import 'dart:convert';

class ParentModel {
  final int? id;
  final String? parentId;
  final String? fatherName;
  final String? motherName;
  final String? phone;
  final String? occupation;
  final String? address;
  final String? emergencyContact;
  final int? familyId;
  final String? fatherCnic;
  final String? fatherMobile;
  final String? motherMobile;
  final String? motherOccupation;
  final String? guardianName;
  final String? guardianRelationship;
  final int status;

  ParentModel({
    this.id,
    this.parentId,
    this.fatherName,
    this.motherName,
    this.phone,
    this.occupation,
    this.address,
    this.emergencyContact,
    this.familyId,
    this.fatherCnic,
    this.fatherMobile,
    this.motherMobile,
    this.motherOccupation,
    this.guardianName,
    this.guardianRelationship,
    this.status = 1,
  });

  ParentModel copyWith({
    int? id,
    String? parentId,
    String? fatherName,
    String? motherName,
    String? phone,
    String? occupation,
    String? address,
    String? emergencyContact,
    int? status,
    int? familyId,
    String? fatherCnic,
    String? fatherMobile,
    String? motherMobile,
    String? motherOccupation,
    String? guardianName,
    String? guardianRelationship,
  }) {
    return ParentModel(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      fatherName: fatherName ?? this.fatherName,
      motherName: motherName ?? this.motherName,
      phone: phone ?? this.phone,
      occupation: occupation ?? this.occupation,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      status: status ?? this.status,
      familyId: familyId ?? this.familyId,
      fatherCnic: fatherCnic ?? this.fatherCnic,
      fatherMobile: fatherMobile ?? this.fatherMobile,
      motherMobile: motherMobile ?? this.motherMobile,
      motherOccupation: motherOccupation ?? this.motherOccupation,
      guardianName: guardianName ?? this.guardianName,
      guardianRelationship: guardianRelationship ?? this.guardianRelationship,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'parent_id': parentId,
      'father_name': fatherName,
      'mother_name': motherName,
      'phone': phone,
      'occupation': occupation,
      'address': address,
      'emergency_contact': emergencyContact,
      'status': status,
      'family_id': familyId,
      'father_cnic': fatherCnic,
      'father_mobile': fatherMobile,
      'mother_mobile': motherMobile,
      'mother_occupation': motherOccupation,
      'guardian_name': guardianName,
      'guardian_relationship': guardianRelationship,
    };
  }

  factory ParentModel.fromMap(Map<String, dynamic> map) {
    return ParentModel(
      id: map['id'],
      parentId: map['parent_id'],
      fatherName: map['father_name'],
      motherName: map['mother_name'],
      phone: map['phone'],
      occupation: map['occupation'],
      address: map['address'],
      emergencyContact: map['emergency_contact'],
      status: map['status'] ?? 1,
      familyId: map['family_id'],
      fatherCnic: map['father_cnic'],
      fatherMobile: map['father_mobile'],
      motherMobile: map['mother_mobile'],
      motherOccupation: map['mother_occupation'],
      guardianName: map['guardian_name'],
      guardianRelationship: map['guardian_relationship'],
    );
  }

  String toJson() => json.encode(toMap());

  factory ParentModel.fromJson(String source) =>
      ParentModel.fromMap(json.decode(source));
}
