import 'dart:convert';

class DateSheetModel {
  final int? id;
  final int examId;
  final int subjectId;
  final String date;
  final String startTime;
  final String endTime;
  final String? roomNo;
  final String? invigilator;

  DateSheetModel({
    this.id,
    required this.examId,
    required this.subjectId,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.roomNo,
    this.invigilator,
  });

  DateSheetModel copyWith({
    int? id,
    int? examId,
    int? subjectId,
    String? date,
    String? startTime,
    String? endTime,
    String? roomNo,
    String? invigilator,
  }) {
    return DateSheetModel(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      subjectId: subjectId ?? this.subjectId,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      roomNo: roomNo ?? this.roomNo,
      invigilator: invigilator ?? this.invigilator,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exam_id': examId,
      'subject_id': subjectId,
      'exam_date': date,
      'start_time': startTime,
      'end_time': endTime,
      'room_no': roomNo,
      'invigilator': invigilator,
    };
  }

  factory DateSheetModel.fromMap(Map<String, dynamic> map) {
    return DateSheetModel(
      id: map['id'],
      examId: map['exam_id'],
      subjectId: map['subject_id'],
      date: map['exam_date'] ?? '',
      startTime: map['start_time'] ?? '',
      endTime: map['end_time'] ?? '',
      roomNo: map['room_no'],
      invigilator: map['invigilator'],
    );
  }

  String toJson() => json.encode(toMap());

  factory DateSheetModel.fromJson(String source) => DateSheetModel.fromMap(json.decode(source));
}
