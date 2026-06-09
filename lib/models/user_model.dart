import 'dart:convert';

class UserModel {
  final int? id;
  final String role;
  final String username;
  final String password;
  final String? email;
  final String? phone;
  final int status;
  final String? createdAt;

  UserModel({
    this.id,
    required this.role,
    required this.username,
    required this.password,
    this.email,
    this.phone,
    this.status = 1,
    this.createdAt,
  });

  UserModel copyWith({
    int? id,
    String? role,
    String? username,
    String? password,
    String? email,
    String? phone,
    int? status,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      role: role ?? this.role,
      username: username ?? this.username,
      password: password ?? this.password,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'role': role,
      'username': username,
      'password': password,
      'email': email,
      'phone': phone,
      'status': status,
      'created_at': createdAt,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      role: map['role'] ?? '',
      username: map['username'] ?? '',
      password: map['password'] ?? '',
      email: map['email'],
      phone: map['phone'],
      status: map['status'] ?? 1,
      createdAt: map['created_at'],
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) => UserModel.fromMap(json.decode(source));
}
