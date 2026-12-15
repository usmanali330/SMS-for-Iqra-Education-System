class ExpenseModel {
  final int? id;
  final String date;
  final String category;
  final int amount;
  final String paidTo;
  final String method;
  final String? description;
  final String? receiptImagePath;
  final int cashbookEntryId;
  final String? voidReason;
  const ExpenseModel({this.id,required this.date,required this.category,required this.amount,required this.paidTo,required this.method,this.description,this.receiptImagePath,required this.cashbookEntryId,this.voidReason});
  bool get isVoided=>voidReason!=null;
  factory ExpenseModel.fromMap(Map<String,dynamic> m)=>ExpenseModel(id:m['id'] as int,date:m['entry_date'] as String,category:m['category'] as String,amount:m['amount'] as int,paidTo:m['paid_to'] as String,method:m['method'] as String,description:m['description'] as String?,receiptImagePath:m['receipt_image_path'] as String?,cashbookEntryId:m['cashbook_entry_id'] as int,voidReason:m['void_reason'] as String?);
}
