import 'dart:convert';

class TeacherModel {
  final int? id;
  final String? teacherId;
  final String? employeeId;
  final String name;
  final String? email;
  final String? phone;
  final String? qualification;
  final String? designation;
  final String? joiningDate;
  final double? salary;
  final String? address;
  final int status;

  TeacherModel({
    this.id,
    this.teacherId,
    this.employeeId,
    required this.name,
    this.email,
    this.phone,
    this.qualification,
    this.designation,
    this.joiningDate,
    this.salary,
    this.address,
    this.status = 1,
  });

  TeacherModel copyWith({
    int? id,
    String? teacherId,
    String? employeeId,
    String? name,
    String? email,
    String? phone,
    String? qualification,
    String? designation,
    String? joiningDate,
    double? salary,
    String? address,
    int? status,
  }) {
    return TeacherModel(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      employeeId: employeeId ?? this.employeeId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      qualification: qualification ?? this.qualification,
      designation: designation ?? this.designation,
      joiningDate: joiningDate ?? this.joiningDate,
      salary: salary ?? this.salary,
      address: address ?? this.address,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teacher_id': teacherId,
      'employee_id': employeeId,
      'name': name,
      'email': email,
      'phone': phone,
      'qualification': qualification,
      'designation': designation,
      'joining_date': joiningDate,
      'salary': salary,
      'address': address,
      'status': status,
    };
  }

  factory TeacherModel.fromMap(Map<String, dynamic> map) {
    return TeacherModel(
      id: map['id'],
      teacherId: map['teacher_id'],
      employeeId: map['employee_id'],
      name: map['name'] ?? '',
      email: map['email'],
      phone: map['phone'],
      qualification: map['qualification'],
      designation: map['designation'],
      joiningDate: map['joining_date'],
      salary: map['salary']?.toDouble(),
      address: map['address'],
      status: map['status'] ?? 1,
    );
  }

  String toJson() => json.encode(toMap());

  factory TeacherModel.fromJson(String source) => TeacherModel.fromMap(json.decode(source));
}
