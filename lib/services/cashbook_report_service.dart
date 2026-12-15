import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/cashbook_model.dart';

class CashbookReportService {
  static String csv(List<CashbookEntry> entries) {
    String q(String? v) => '"${(v ?? '').replaceAll('"','""')}"';
    String amount(int minor) => '${(minor ~/ 100)}.${(minor % 100).abs().toString().padLeft(2,'0')}';
    return ['Date,Voucher,Type,Head,Account,Amount,Method,Reference,Description,Status,Void reason',...entries.map((e)=>[e.date,q(e.voucher),e.type,q(e.headName),q(e.accountName),amount(e.amount),q(e.method),q(e.reference),q(e.description),e.isVoided?'Voided':'Posted',q(e.voidReason)].join(','))].join('\r\n');
  }
  static Future<Uint8List> pdf({required String title,required List<CashbookEntry> entries,required int income,required int expense,required int closingBalance}) async {
    final doc=pw.Document();
    doc.addPage(pw.MultiPage(pageFormat:PdfPageFormat.a4.landscape,build:(context)=>[
      pw.Text(title,style:pw.TextStyle(fontSize:20,fontWeight:pw.FontWeight.bold)),
      pw.SizedBox(height:8),pw.Text('Income: ${income ~/ 100}.${(income % 100).abs().toString().padLeft(2,'0')}  |  Expense: ${expense ~/ 100}.${(expense % 100).abs().toString().padLeft(2,'0')}  |  Closing balance: ${closingBalance ~/ 100}.${(closingBalance % 100).abs().toString().padLeft(2,'0')}'),pw.SizedBox(height:12),
      pw.TableHelper.fromTextArray(headers:['Date','Voucher','Type','Head','Account','Amount','Method','Reference','Status'],data:entries.map((e)=>[e.date,e.voucher,e.type,e.headName??'',e.accountName,'${e.amount ~/ 100}.${(e.amount % 100).abs().toString().padLeft(2,'0')}',e.method,e.reference??'',e.isVoided?'VOID: ${e.voidReason}':'Posted']).toList(),headerStyle:pw.TextStyle(fontWeight:pw.FontWeight.bold),cellStyle:const pw.TextStyle(fontSize:8)),
    ])); return doc.save();
  }
}
