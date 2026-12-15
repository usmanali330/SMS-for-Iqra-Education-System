import 'package:sqflite/sqflite.dart';

import 'database_constants.dart';

class CashbookSchema {
  static Future<void> createTables(DatabaseExecutor db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableCashbookAccounts} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE,
      type TEXT NOT NULL CHECK(type IN ('Cash','Bank')),
      opening_balance INTEGER NOT NULL DEFAULT 0,
      opening_date TEXT NOT NULL,
      active INTEGER NOT NULL DEFAULT 1,
      created_at TEXT NOT NULL
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableAccountHeads} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      type TEXT NOT NULL CHECK(type IN ('Income','Expense')),
      active INTEGER NOT NULL DEFAULT 1,
      UNIQUE(name, type)
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableCashbookEntries} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      entry_date TEXT NOT NULL,
      voucher_no TEXT NOT NULL UNIQUE,
      entry_type TEXT NOT NULL CHECK(entry_type IN ('Income','Expense','Transfer')),
      head_id INTEGER,
      account_id INTEGER NOT NULL,
      destination_account_id INTEGER,
      amount INTEGER NOT NULL CHECK(amount > 0),
      method TEXT NOT NULL,
      reference TEXT,
      description TEXT,
      source_module TEXT,
      source_id TEXT,
      void_reason TEXT,
      voided_at TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY(head_id) REFERENCES ${DatabaseConstants.tableAccountHeads}(id),
      FOREIGN KEY(account_id) REFERENCES ${DatabaseConstants.tableCashbookAccounts}(id),
      FOREIGN KEY(destination_account_id) REFERENCES ${DatabaseConstants.tableCashbookAccounts}(id)
    )''');
    await db.execute('CREATE UNIQUE INDEX IF NOT EXISTS uq_cashbook_source ON ${DatabaseConstants.tableCashbookEntries}(source_module, source_id) WHERE source_module IS NOT NULL AND source_id IS NOT NULL');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_cashbook_date ON ${DatabaseConstants.tableCashbookEntries}(entry_date, id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_cashbook_head ON ${DatabaseConstants.tableCashbookEntries}(head_id, entry_date)');
    await db.execute('''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableExpenses} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      entry_date TEXT NOT NULL,
      category TEXT NOT NULL,
      amount INTEGER NOT NULL CHECK(amount > 0),
      paid_to TEXT NOT NULL,
      method TEXT NOT NULL,
      description TEXT,
      receipt_image_path TEXT,
      cashbook_entry_id INTEGER NOT NULL UNIQUE,
      void_reason TEXT,
      voided_at TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY(cashbook_entry_id) REFERENCES ${DatabaseConstants.tableCashbookEntries}(id)
    )''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_expenses_date_category ON ${DatabaseConstants.tableExpenses}(entry_date, category)');
    await db.execute("INSERT OR IGNORE INTO ${DatabaseConstants.tableCashbookAccounts}(name,type,opening_balance,opening_date,created_at) VALUES ('Cash','Cash',0,?,?)", [DateTime.now().toIso8601String().substring(0, 10), DateTime.now().toIso8601String()]);
    await db.execute("INSERT OR IGNORE INTO ${DatabaseConstants.tableAccountHeads}(name,type) VALUES ('School Fees','Income')");
  }
}
