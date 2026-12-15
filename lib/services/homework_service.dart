import '../models/homework_model.dart';
import '../repositories/homework_repository.dart';

class HomeworkService {
  final _repository=HomeworkRepository();
  Future<List<HomeworkModel>> diary({required String date,int? classId,String? section})=>_repository.list(date:date,classId:classId,section:section);
  Future<List<HomeworkModel>> history({required int classId,required String section})=>_repository.history(classId:classId,section:section);
  Future<int> save(HomeworkModel homework)async{if(homework.className.trim().isEmpty||homework.section.trim().isEmpty||homework.details.trim().isEmpty)throw ArgumentError('Class, section, and details are required');final d=DateTime.tryParse(homework.date),due=DateTime.tryParse(homework.dueDate);if(d==null||due==null)throw ArgumentError('Enter valid assigned and due dates');if(due.isBefore(d))throw ArgumentError('Due date cannot be before assigned date');return _repository.save(homework);}
  Future<void> markChecked(int id)=>_repository.setStatus(id,'Checked');
  Future<int> copy(HomeworkModel source,{required String date,required String dueDate})=>save(HomeworkModel(classId:source.classId,className:source.className,section:source.section,subjectId:source.subjectId,subjectName:source.subjectName,teacherId:source.teacherId,teacherName:source.teacherName,date:date,dueDate:dueDate,details:source.details,attachmentPath:source.attachmentPath,status:'Assigned'));
}
