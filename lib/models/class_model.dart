import 'dart:convert';

class ClassModel {
  final int? id;
  final String className;
  final String? section;
  final String? classTeacher;
  final String? roomNo;
  final int? capacity;

  ClassModel({
    this.id,
    required this.className,
    this.section,
    this.classTeacher,
    this.roomNo,
    this.capacity,
  });

  ClassModel copyWith({
    int? id,
    String? className,
    String? section,
    String? classTeacher,
    String? roomNo,
    int? capacity,
  }) {
    return ClassModel(
      id: id ?? this.id,
      className: className ?? this.className,
      section: section ?? this.section,
      classTeacher: classTeacher ?? this.classTeacher,
      roomNo: roomNo ?? this.roomNo,
      capacity: capacity ?? this.capacity,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'class_name': className,
      'section': section,
      'class_teacher': classTeacher,
      'room_no': roomNo,
      'capacity': capacity,
    };
  }

  factory ClassModel.fromMap(Map<String, dynamic> map) {
    return ClassModel(
      id: map['id'],
      className: map['class_name'] ?? '',
      section: map['section'],
      classTeacher: map['class_teacher'],
      roomNo: map['room_no'],
      capacity: map['capacity'],
    );
  }

  String toJson() => json.encode(toMap());

  factory ClassModel.fromJson(String source) => ClassModel.fromMap(json.decode(source));
}
