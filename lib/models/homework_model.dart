class HomeworkModel {
  final int? id;
  final int classId;
  final String className;
  final String section;
  final int subjectId;
  final String subjectName;
  final int teacherId;
  final String teacherName;
  final String date;
  final String dueDate;
  final String details;
  final String? attachmentPath;
  final String status;
  const HomeworkModel({this.id,required this.classId,required this.className,required this.section,required this.subjectId,required this.subjectName,required this.teacherId,required this.teacherName,required this.date,required this.dueDate,required this.details,this.attachmentPath,this.status='Assigned'});
  factory HomeworkModel.fromMap(Map<String,dynamic> m)=>HomeworkModel(id:m['id'] as int?,classId:m['class_id'] as int,className:m['class_name'] as String,section:m['section'] as String,subjectId:m['subject_id'] as int,subjectName:m['subject_name'] as String,teacherId:m['teacher_id'] as int,teacherName:m['teacher_name'] as String,date:m['assigned_date'] as String,dueDate:m['due_date'] as String,details:m['details'] as String,attachmentPath:m['attachment_path'] as String?,status:m['status'] as String? ?? 'Assigned');
  Map<String,Object?> toMap()=>{'class_id':classId,'section':section,'subject_id':subjectId,'teacher_id':teacherId,'assigned_date':date,'due_date':dueDate,'details':details,'attachment_path':attachmentPath,'status':status};
}
