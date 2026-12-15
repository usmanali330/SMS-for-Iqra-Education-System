import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../models/cashbook_model.dart';

class CashbookRepository {
  final DatabaseHelper _helper = DatabaseHelper();
  Future<List<CashbookAccount>> accounts({DatabaseExecutor? executor}) async {
    final db = executor ?? await _helper.database; if (db == null) return [];
    final rows = await db.query(DatabaseConstants.tableCashbookAccounts, orderBy:'name'); return rows.map(CashbookAccount.fromMap).toList();
  }
  Future<List<AccountHead>> heads({String? type, DatabaseExecutor? executor}) async {
    final db = executor ?? await _helper.database; if (db == null) return [];
    final rows = await db.query(DatabaseConstants.tableAccountHeads, where:type == null ? 'active=1' : 'active=1 AND type=?', whereArgs:type == null ? null : [type], orderBy:'type,name'); return rows.map(AccountHead.fromMap).toList();
  }
  Future<int> addAccount({required String name,required String type,required int openingBalance,required String openingDate}) async { final db=await _helper.database; if(db==null) throw StateError('Database unavailable'); return db.insert(DatabaseConstants.tableCashbookAccounts,{'name':name.trim(),'type':type,'opening_balance':openingBalance,'opening_date':openingDate,'created_at':DateTime.now().toIso8601String()}); }
  Future<int> addHead({required String name,required String type}) async { final db=await _helper.database; if(db==null) throw StateError('Database unavailable'); return db.insert(DatabaseConstants.tableAccountHeads,{'name':name.trim(),'type':type}); }
  Future<List<CashbookEntry>> entries({String? from,String? to,int? accountId,int? headId,String? query,bool includeVoided=true}) async {
    final db=await _helper.database; if(db==null) return [];
    final conditions=<String>[]; final args=<Object?>[];
    if(from!=null){conditions.add('e.entry_date>=?');args.add(from);} if(to!=null){conditions.add('e.entry_date<=?');args.add(to);} if(accountId!=null){conditions.add('(e.account_id=? OR e.destination_account_id=?)');args..add(accountId)..add(accountId);} if(headId!=null){conditions.add('e.head_id=?');args.add(headId);} if(!includeVoided){conditions.add('e.void_reason IS NULL');} if(query!=null&&query.trim().isNotEmpty){conditions.add('(e.voucher_no LIKE ? OR e.description LIKE ? OR e.reference LIKE ? OR h.name LIKE ?)'); final q='%${query.trim()}%'; args..add(q)..add(q)..add(q)..add(q);}
    final rows=await db.rawQuery('SELECT e.*,h.name AS head_name,a.name AS account_name FROM ${DatabaseConstants.tableCashbookEntries} e LEFT JOIN ${DatabaseConstants.tableAccountHeads} h ON h.id=e.head_id JOIN ${DatabaseConstants.tableCashbookAccounts} a ON a.id=e.account_id ${conditions.isEmpty?'':'WHERE ${conditions.join(' AND ')}'} ORDER BY e.entry_date DESC,e.id DESC',args);
    return rows.map(CashbookEntry.fromMap).toList();
  }
  Future<void> voidEntry(int id,String reason) async { final db=await _helper.database; if(db==null) throw StateError('Database unavailable'); final count=await db.update(DatabaseConstants.tableCashbookEntries,{'void_reason':reason.trim(),'voided_at':DateTime.now().toIso8601String()},where:'id=? AND void_reason IS NULL',whereArgs:[id]); if(count!=1) throw StateError('Entry already voided or missing'); }
  Future<int> balance(int accountId,{String? throughDate}) async {
    final db=await _helper.database; if(db==null) return 0;
    final r=await db.rawQuery('SELECT a.opening_balance + COALESCE(SUM(CASE WHEN e.void_reason IS NOT NULL THEN 0 WHEN e.entry_type="Income" AND e.account_id=a.id THEN e.amount WHEN e.entry_type="Expense" AND e.account_id=a.id THEN -e.amount WHEN e.entry_type="Transfer" AND e.account_id=a.id THEN -e.amount WHEN e.entry_type="Transfer" AND e.destination_account_id=a.id THEN e.amount ELSE 0 END),0) AS balance FROM ${DatabaseConstants.tableCashbookAccounts} a LEFT JOIN ${DatabaseConstants.tableCashbookEntries} e ON e.entry_date>=a.opening_date AND (? IS NULL OR e.entry_date<=?) WHERE a.id=? GROUP BY a.id',[throughDate,throughDate,accountId]); return (r.first['balance'] as num).toInt();
  }
  Future<int> totalBalance({int? accountId,String? throughDate}) async {
    final allAccounts=await accounts();
    final selected=accountId==null?allAccounts:allAccounts.where((a)=>a.id==accountId);
    var total=0;
    for(final account in selected){
      total+=await balance(account.id,throughDate:throughDate);
    }
    return total;
  }
}
