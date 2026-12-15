class CashbookAccount {
  final int id;
  final String name;
  final String type;
  final int openingBalance;
  final String openingDate;
  final bool active;
  const CashbookAccount({required this.id, required this.name, required this.type, required this.openingBalance, required this.openingDate, required this.active});
  factory CashbookAccount.fromMap(Map<String,dynamic> m) => CashbookAccount(id:m['id'] as int,name:m['name'] as String,type:m['type'] as String,openingBalance:m['opening_balance'] as int,openingDate:m['opening_date'] as String,active:(m['active'] as int)==1);
}

class AccountHead {
  final int id; final String name; final String type; final bool active;
  const AccountHead({required this.id,required this.name,required this.type,required this.active});
  factory AccountHead.fromMap(Map<String,dynamic> m) => AccountHead(id:m['id'] as int,name:m['name'] as String,type:m['type'] as String,active:(m['active'] as int)==1);
}

class CashbookEntry {
  final int id; final String date; final String voucher; final String type; final int? headId; final String? headName; final int accountId; final String accountName; final int? destinationAccountId; final int amount; final String method; final String? reference; final String? description; final String? sourceModule; final String? sourceId; final String? voidReason;
  const CashbookEntry({required this.id,required this.date,required this.voucher,required this.type,this.headId,this.headName,required this.accountId,required this.accountName,this.destinationAccountId,required this.amount,required this.method,this.reference,this.description,this.sourceModule,this.sourceId,this.voidReason});
  bool get isVoided => voidReason != null;
  factory CashbookEntry.fromMap(Map<String,dynamic> m) => CashbookEntry(id:m['id'] as int,date:m['entry_date'] as String,voucher:m['voucher_no'] as String,type:m['entry_type'] as String,headId:m['head_id'] as int?,headName:m['head_name'] as String?,accountId:m['account_id'] as int,accountName:m['account_name'] as String,destinationAccountId:m['destination_account_id'] as int?,amount:m['amount'] as int,method:m['method'] as String,reference:m['reference'] as String?,description:m['description'] as String?,sourceModule:m['source_module'] as String?,sourceId:m['source_id'] as String?,voidReason:m['void_reason'] as String?);
}
