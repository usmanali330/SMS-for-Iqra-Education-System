import 'dart:convert';
import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../models/discipline_incident_model.dart';
import '../models/syllabus_topic_model.dart';
import '../repositories/student_development_repository.dart';
import '../repositories/teacher_performance_repository.dart';

class StudentDevelopmentService {
  final _repo = StudentDevelopmentRepository();
  final _perf = TeacherPerformanceRepository();
  final _helper = DatabaseHelper();
  Future<List<SyllabusTopic>> topics({
    String? session,
    int? classId,
    int? subjectId,
    int? teacherId,
  }) => _repo.topics(
    session: session,
    classId: classId,
    subjectId: subjectId,
    teacherId: teacherId,
  );
  Future<int> saveTopic(SyllabusTopic t) async {
    if (t.session.trim().isEmpty ||
        t.term.trim().isEmpty ||
        t.chapter.trim().isEmpty ||
        t.topic.trim().isEmpty)
      throw ArgumentError('Session, term, chapter, and topic are required');
    if (DateTime.tryParse(t.plannedDate) == null)
      throw ArgumentError('Planned date is invalid');
    if (t.completionDate != null &&
        DateTime.tryParse(t.completionDate!) == null)
      throw ArgumentError('Completion date is invalid');
    return _repo.saveTopic(t);
  }

  Future<void> updateTopicStatus(
    SyllabusTopic t,
    String status, {
    String? remarks,
  }) => _repo.updateTopicStatus(
    t.id!,
    status,
    completionDate: status == 'Completed'
        ? DateTime.now().toIso8601String().substring(0, 10)
        : null,
    remarks: remarks ?? t.remarks,
  );
  Future<int> copySession(String from, String to) =>
      _repo.copySession(from, to);
  Future<Map<String, double?>> progress() async {
    final db = await _helper.database;
    if (db == null) return {};
    final rows = await db.rawQuery(
      'SELECT session,class_id,subject_id,teacher_id,COUNT(*) total,SUM(CASE WHEN status="Completed" THEN 1 ELSE 0 END) completed FROM ${DatabaseConstants.tableSyllabusTopics} GROUP BY session,class_id,subject_id,teacher_id ORDER BY session DESC',
    );
    return {
      for (final r in rows)
        '${r['session']}|${r['class_id']}|${r['subject_id']}|${r['teacher_id']}':
            (r['completed'] as num) / (r['total'] as num) * 100,
    };
  }

  Future<List<DisciplineIncident>> incidents({
    int? studentId,
    int? classId,
    String? status,
  }) => _repo.incidents(studentId: studentId, classId: classId, status: status);
  Future<int> saveIncident({
    required int studentId,
    required int? classId,
    required String date,
    required String type,
    required String severity,
    required String description,
    required String action,
    required String reportedBy,
    int fineAmount = 0,
  }) async {
    if (DateTime.tryParse(date) == null ||
        description.trim().isEmpty ||
        reportedBy.trim().isEmpty)
      throw ArgumentError('Enter a valid date, description, and reporter');
    if (fineAmount < 0) throw ArgumentError('Fine amount cannot be negative');
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    return db.insert(DatabaseConstants.tableDisciplineIncidents, {
      'student_id': studentId,
      'class_id': classId,
      'incident_date': date,
      'incident_type': type,
      'severity': severity,
      'description': description.trim(),
      'action_taken': action,
      'reported_by': reportedBy.trim(),
      'status': 'Open',
      'fine_amount': fineAmount,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> resolveIncident(int id) => _repo.resolveIncident(id);
  Future<int> confirmFine(DisciplineIncident i) async {
    if (i.id == null || i.fineAmount <= 0)
      throw ArgumentError('Incident has no chargeable fine');
    final student = await _helper.database;
    final row = await student?.query(
      DatabaseConstants.tableStudents,
      columns: [DatabaseConstants.colStudentClassId],
      where: 'id=?',
      whereArgs: [i.studentId],
      limit: 1,
    );
    final classId = row?.isNotEmpty == true
        ? (row!.first[DatabaseConstants.colStudentClassId] as int?)
        : null;
    if (classId == null) throw StateError('Student has no class assigned');
    return _repo.createFineFee(
      incidentId: i.id!,
      studentId: i.studentId,
      classId: classId,
      amount: i.fineAmount,
      date: DateTime.now().toIso8601String().substring(0, 10),
    );
  }

  Future<List<Map<String, Object?>>> criteria() => _perf.criteria();
  Future<void> saveCriteria(List<Map<String, Object?>> rows) =>
      _perf.saveCriteria(rows);
  Future<Map<String, Object?>> performanceData(
    int teacherId,
    String periodType,
    String period,
  ) => _perf.autoData(teacherId, periodType, period);
  Future<List<Map<String, Object?>>> performanceHistory(int teacherId) =>
      _perf.history(teacherId);
  Future<void> saveEvaluation({
    required int teacherId,
    required String periodType,
    required String period,
    required String remarks,
    required Map<String, double?> scores,
    required List<Map<String, Object?>> criteria,
    required Map<String, Object?> autoData,
  }) async {
    var weightedScore = 0.0;
    var includedWeight = 0;
    for (final c in criteria) {
      final v = scores[c['name'] as String];
      final w = c['weight'] as int;
      if (v != null) {
        if (v < 0 || v > 100) {
          throw ArgumentError('Evaluation scores must be between 0 and 100');
        }
        if (w > 0) {
          weightedScore += v * w;
          includedWeight += w;
        }
      }
    }
    final score = includedWeight == 0 ? null : weightedScore / includedWeight;
    final data = <String, Object?>{'scores': scores, 'auto': autoData};
    await _perf.saveEvaluation(
      teacherId: teacherId,
      periodType: periodType,
      period: period,
      score: score,
      remarks: remarks,
      data: data,
    );
  }

  Future<Map<String, Object?>> decodeHistory(Map<String, Object?> row) =>
      Future.value(
        jsonDecode(row['data_json'] as String) as Map<String, Object?>,
      );
}
