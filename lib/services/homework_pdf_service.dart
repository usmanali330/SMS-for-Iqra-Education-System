import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/homework_model.dart';

class HomeworkPdfService {
  static Future<Uint8List> buildDiary({required String date,required String className,required String section,required List<HomeworkModel> entries})async{final doc=pw.Document();doc.addPage(pw.MultiPage(pageFormat:PdfPageFormat.a4,build:(_)=>[
    pw.Text('DAILY HOMEWORK DIARY',style:pw.TextStyle(fontSize:20,fontWeight:pw.FontWeight.bold)),
    pw.SizedBox(height:8),pw.Text('Date: $date    Class: $className    Section: $section'),pw.SizedBox(height:14),
    if(entries.isEmpty)pw.Text('No homework assigned for this class and date.'),
    ...entries.map((e)=>pw.Container(margin:const pw.EdgeInsets.only(bottom:12),padding:const pw.EdgeInsets.all(10),decoration:pw.BoxDecoration(border:pw.Border.all(color:PdfColors.grey400)),child:pw.Column(crossAxisAlignment:pw.CrossAxisAlignment.start,children:[pw.Text(e.subjectName,style:pw.TextStyle(fontSize:14,fontWeight:pw.FontWeight.bold)),pw.Text('Teacher: ${e.teacherName} · Due: ${e.dueDate} · ${e.status}'),pw.SizedBox(height:4),pw.Text(e.details),if(e.attachmentPath!=null)pw.Text('Attachment: ${e.attachmentPath}')]))),
  ]));return doc.save();}
}
