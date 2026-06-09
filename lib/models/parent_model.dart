import 'dart:convert';

class ParentModel {
  final int? id;
  final String? parentId;
  final String? fatherName;
  final String? motherName;
  final String? phone;
  final String? email;
  final String? occupation;
  final String? address;
  final String? emergencyContact;
  final int status;

  ParentModel({
    this.id,
    this.parentId,
    this.fatherName,
    this.motherName,
    this.phone,
    this.email,
    this.occupation,
    this.address,
    this.emergencyContact,
    this.status = 1,
  });

  ParentModel copyWith({
    int? id,
    String? parentId,
    String? fatherName,
    String? motherName,
    String? phone,
    String? email,
    String? occupation,
    String? address,
    String? emergencyContact,
    int? status,
  }) {
    return ParentModel(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      fatherName: fatherName ?? this.fatherName,
      motherName: motherName ?? this.motherName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      occupation: occupation ?? this.occupation,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'parent_id': parentId,
      'father_name': fatherName,
      'mother_name': motherName,
      'phone': phone,
      'email': email,
      'occupation': occupation,
      'address': address,
      'emergency_contact': emergencyContact,
      'status': status,
    };
  }

  factory ParentModel.fromMap(Map<String, dynamic> map) {
    return ParentModel(
      id: map['id'],
      parentId: map['parent_id'],
      fatherName: map['father_name'],
      motherName: map['mother_name'],
      phone: map['phone'],
      email: map['email'],
      occupation: map['occupation'],
      address: map['address'],
      emergencyContact: map['emergency_contact'],
      status: map['status'] ?? 1,
    );
  }

  String toJson() => json.encode(toMap());

  factory ParentModel.fromJson(String source) => ParentModel.fromMap(json.decode(source));
}
