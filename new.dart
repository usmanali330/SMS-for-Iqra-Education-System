Future<Database> _initDatabase() async {
  Directory documentsDirectory = await getApplicationDocumentsDirectory();
  String path = join(documentsDirectory.path, DatabaseConstants.dbName);
  
  // ADD THIS LINE TO SEE THE PATH IN THE CONSOLE
  print("===============================================");
  print("DATABASE LOCATION: $path");
  print("===============================================");
  
  return await openDatabase(
    path,
    version: DatabaseConstants.dbVersion,
    onCreate: _onCreate,
    onUpgrade: _onUpgrade,
    onConfigure: _onConfigure,
  );
}