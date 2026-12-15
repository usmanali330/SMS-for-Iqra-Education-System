import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';
import '../database/database_helper.dart';

/// Shared idempotent cashbook posting API for application modules.
class CashbookPostingService {
  final DatabaseHelper _helper=DatabaseHelper();
  Future<int> post({required String date,required String type,required int headId,required int accountId,required int amount,required String method,String? reference,String? description,required String sourceModule,required String sourceId,DatabaseExecutor? executor}) async {
    if(amount<=0) throw ArgumentError.value(amount,'amount','Must be positive integer minor units');
    if(!['Income','Expense'].contains(type)) throw ArgumentError.value(type,'type');
    final db=executor??await _helper.database; if(db==null) throw StateError('Database unavailable');
    final existing=await db.query(DatabaseConstants.tableCashbookEntries,columns:['id'],where:'source_module=? AND source_id=?',whereArgs:[sourceModule,sourceId],limit:1);
    if(existing.isNotEmpty) return existing.first['id'] as int;
    final voucher='${type=='Income'?'CR':'CP'}-${DateTime.now().microsecondsSinceEpoch}';
    return db.insert(DatabaseConstants.tableCashbookEntries,{'entry_date':date,'voucher_no':voucher,'entry_type':type,'head_id':headId,'account_id':accountId,'amount':amount,'method':method,'reference':reference,'description':description,'source_module':sourceModule,'source_id':sourceId,'created_at':DateTime.now().toIso8601String()});
  }
  Future<int> transfer({required String date,required int fromAccountId,required int toAccountId,required int amount,required String method,String? reference,String? description}) async {
    if(fromAccountId==toAccountId||amount<=0) throw ArgumentError('Choose two different accounts and a positive amount');
    final db=await _helper.database; if(db==null) throw StateError('Database unavailable');
    return db.insert(DatabaseConstants.tableCashbookEntries,{'entry_date':date,'voucher_no':'TR-${DateTime.now().microsecondsSinceEpoch}','entry_type':'Transfer','account_id':fromAccountId,'destination_account_id':toAccountId,'amount':amount,'method':method,'reference':reference,'description':description,'created_at':DateTime.now().toIso8601String()});
  }
  Future<int> postWithExecutor({required DatabaseExecutor executor,required String date,required String type,required int headId,required int accountId,required int amount,required String method,String? reference,String? description,required String sourceModule,required String sourceId}) => post(date:date,type:type,headId:headId,accountId:accountId,amount:amount,method:method,reference:reference,description:description,sourceModule:sourceModule,sourceId:sourceId,executor:executor);

  Future<void> updateLinkedExpense({required DatabaseExecutor executor,required int entryId,required String date,required int headId,required int amount,required String method,String? reference,String? description}) async {
    if(amount<=0) throw ArgumentError.value(amount,'amount','Must be positive integer minor units');
    await executor.update(DatabaseConstants.tableCashbookEntries,{'entry_date':date,'head_id':headId,'amount':amount,'method':method,'reference':reference,'description':description},where:'id=? AND entry_type=? AND source_module=? AND void_reason IS NULL',whereArgs:[entryId,'Expense','expense']);
  }
}
