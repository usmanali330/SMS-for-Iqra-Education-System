import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../models/expense_model.dart';

class ExpenseRepository {
  final _helper=DatabaseHelper();
  Future<List<ExpenseModel>> list({String? from,String? to,String? category,String? method,String? query,bool includeVoided=true}) async {
    final db=await _helper.database;if(db==null)return [];
    final where=<String>[];final args=<Object?>[];
    if(from!=null){where.add('entry_date>=?');args.add(from);}if(to!=null){where.add('entry_date<=?');args.add(to);}if(category!=null){where.add('category=?');args.add(category);}if(method!=null){where.add('method=?');args.add(method);}if(!includeVoided)where.add('void_reason IS NULL');if(query!=null&&query.trim().isNotEmpty){where.add('(paid_to LIKE ? OR description LIKE ? OR category LIKE ?)');final q='%${query.trim()}%';args..add(q)..add(q)..add(q);}
    final maps=await db.query(DatabaseConstants.tableExpenses,where:where.isEmpty?null:where.join(' AND '),whereArgs:args.isEmpty?null:args,orderBy:'entry_date DESC,id DESC');return maps.map(ExpenseModel.fromMap).toList();
  }
  Future<int> insert(DatabaseExecutor db,Map<String,Object?> values)=>db.insert(DatabaseConstants.tableExpenses,values);
  Future<int> update(DatabaseExecutor db,int id,Map<String,Object?> values)=>db.update(DatabaseConstants.tableExpenses,values,where:'id=? AND void_reason IS NULL',whereArgs:[id]);
  Future<void> voidExpense(Database db,int id,String reason) async {await db.transaction((txn)async{final row=await txn.query(DatabaseConstants.tableExpenses,where:'id=? AND void_reason IS NULL',whereArgs:[id],limit:1);if(row.isEmpty)throw StateError('Expense is already voided or missing');final e=ExpenseModel.fromMap(row.first);final now=DateTime.now().toIso8601String();await txn.update(DatabaseConstants.tableExpenses,{'void_reason':reason.trim(),'voided_at':now},where:'id=?',whereArgs:[id]);await txn.update(DatabaseConstants.tableCashbookEntries,{'void_reason':reason.trim(),'voided_at':now},where:'id=? AND void_reason IS NULL',whereArgs:[e.cashbookEntryId]);});}
}
