import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../models/expense_model.dart';
import '../repositories/cashbook_repository.dart';
import '../repositories/expense_repository.dart';
import 'cashbook_posting_service.dart';

class ExpenseService {
  final _helper=DatabaseHelper();final _repo=ExpenseRepository();final _cashbook=CashbookRepository();final _posting=CashbookPostingService();
  static const defaultCategories=['Rent','Utilities','Stationery','Maintenance','Transport','Other'];
  Future<List<String>> categories() async {final db=await _helper.database;if(db==null)return defaultCategories;await db.execute('CREATE TABLE IF NOT EXISTS expense_categories (name TEXT PRIMARY KEY, active INTEGER NOT NULL DEFAULT 1)');for(final c in defaultCategories){await db.insert('expense_categories',{'name':c},conflictAlgorithm:ConflictAlgorithm.ignore);}final rows=await db.query('expense_categories',columns:['name'],where:'active=1',orderBy:'name');return rows.map((r)=>r['name'] as String).toList();}
  Future<void> addCategory(String name) async {final n=name.trim();if(n.isEmpty)throw ArgumentError('Category name is required');final db=await _helper.database;if(db==null)throw StateError('Database unavailable');await db.insert('expense_categories',{'name':n,'active':1},conflictAlgorithm:ConflictAlgorithm.abort);}
  Future<void> renameCategory(String oldName,String newName) async {final n=newName.trim();if(n.isEmpty)throw ArgumentError('Category name is required');final db=await _helper.database;if(db==null)throw StateError('Database unavailable');await db.transaction((txn)async{await txn.update('expense_categories',{'name':n},where:'name=?',whereArgs:[oldName]);await txn.update(DatabaseConstants.tableExpenses,{'category':n},where:'category=?',whereArgs:[oldName]);});}
  Future<void> deactivateCategory(String name) async {final db=await _helper.database;if(db==null)throw StateError('Database unavailable');await db.update('expense_categories',{'active':0},where:'name=?',whereArgs:[name]);}
  Future<List<ExpenseModel>> list({String? from,String? to,String? category,String? method,String? query,bool includeVoided=true})=>_repo.list(from:from,to:to,category:category,method:method,query:query,includeVoided:includeVoided);
  int _accountForMethod(List<Map<String,Object?>> rows,String method){final preferred=method.toLowerCase().contains('cash')?'Cash':'Bank';final result=rows.where((r)=>r['type']==preferred);if(result.isNotEmpty)return result.first['id'] as int;return rows.first['id'] as int;}
  Future<int> save({int? id,required String date,required String category,required int amount,required String paidTo,required String method,String? description,String? receiptImagePath}) async {
    if(DateTime.tryParse(date)==null||amount<=0||paidTo.trim().isEmpty||category.trim().isEmpty)throw ArgumentError('Date, category, positive amount, and paid-to are required');
    final db=await _helper.database;if(db==null)throw StateError('Database unavailable');
    return db.transaction((txn)async{
      final heads=await _cashbook.heads(type:'Expense',executor:txn);var head=heads.where((h)=>h.name.toLowerCase()==category.toLowerCase()).firstOrNull;
      if(head==null){final headId=await txn.insert(DatabaseConstants.tableAccountHeads,{'name':category,'type':'Expense'});final all=await _cashbook.heads(type:'Expense',executor:txn);head=all.firstWhere((h)=>h.id==headId);}
      final accounts=await _cashbook.accounts(executor:txn);if(accounts.isEmpty)throw StateError('Create a Cash or Bank account first');final accountId=_accountForMethod(accounts.map((a)=>{'id':a.id,'type':a.type}).toList(),method);
      if(id==null){final tempId='${DateTime.now().microsecondsSinceEpoch}';final entryId=await _posting.postWithExecutor(executor:txn,date:date,type:'Expense',headId:head.id,accountId:accountId,amount:amount,method:method,reference:null,description:'Paid to ${paidTo.trim()}${description==null||description.trim().isEmpty?'':' · ${description.trim()}'}',sourceModule:'expense',sourceId:tempId);return _repo.insert(txn,{'entry_date':date,'category':category,'amount':amount,'paid_to':paidTo.trim(),'method':method,'description':description,'receipt_image_path':receiptImagePath,'cashbook_entry_id':entryId,'created_at':DateTime.now().toIso8601String()});}
      final old=await txn.query(DatabaseConstants.tableExpenses,where:'id=? AND void_reason IS NULL',whereArgs:[id],limit:1);if(old.isEmpty)throw StateError('Expense is voided or missing');final e=ExpenseModel.fromMap(old.first);
      await _posting.updateLinkedExpense(executor:txn,entryId:e.cashbookEntryId,date:date,headId:head.id,amount:amount,method:method,description:'Paid to ${paidTo.trim()}${description==null||description.trim().isEmpty?'':' · ${description.trim()}'}');
      await _repo.update(txn,id,{'entry_date':date,'category':category,'amount':amount,'paid_to':paidTo.trim(),'method':method,'description':description,'receipt_image_path':receiptImagePath});return id;
    });
  }
  Future<void> voidExpense(int id,String reason) async {if(reason.trim().isEmpty)throw ArgumentError('A void reason is required');final db=await _helper.database;if(db==null)throw StateError('Database unavailable');await _repo.voidExpense(db,id,reason);}
}
