import 'dart:convert';

class TimetableModel {
  final int? id;
  final int classId;
  final int subjectId;
  final int? teacherId;
  final String day;
  final String startTime;
  final String endTime;
  final String? roomNo;

  TimetableModel({
    this.id,
    required this.classId,
    required this.subjectId,
    this.teacherId,
    required this.day,
    required this.startTime,
    required this.endTime,
    this.roomNo,
  });

  TimetableModel copyWith({
    int? id,
    int? classId,
    int? subjectId,
    int? teacherId,
    String? day,
    String? startTime,
    String? endTime,
    String? roomNo,
  }) {
    return TimetableModel(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      subjectId: subjectId ?? this.subjectId,
      teacherId: teacherId ?? this.teacherId,
      day: day ?? this.day,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      roomNo: roomNo ?? this.roomNo,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'class_id': classId,
      'subject_id': subjectId,
      'teacher_id': teacherId,
      'day': day,
      'start_time': startTime,
      'end_time': endTime,
      'room_no': roomNo,
    };
  }

  factory TimetableModel.fromMap(Map<String, dynamic> map) {
    return TimetableModel(
      id: map['id'],
      classId: map['class_id'] ?? 0,
      subjectId: map['subject_id'] ?? 0,
      teacherId: map['teacher_id'],
      day: map['day'] ?? '',
      startTime: map['start_time'] ?? '',
      endTime: map['end_time'] ?? '',
      roomNo: map['room_no'],
    );
  }

  String toJson() => json.encode(toMap());

  factory TimetableModel.fromJson(String source) => TimetableModel.fromMap(json.decode(source));
}
