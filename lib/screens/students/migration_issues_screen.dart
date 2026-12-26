import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../database/database_helper.dart';

class MigrationIssuesScreen extends StatefulWidget {
  const MigrationIssuesScreen({super.key});
  @override
  State<MigrationIssuesScreen> createState() => _MigrationIssuesScreenState();
}

class _MigrationIssuesScreenState extends State<MigrationIssuesScreen> {
  late Future<List<Map<String, Object?>>> _issues;
  @override
  void initState() {
    super.initState();
    _issues = _load();
  }

  Future<List<Map<String, Object?>>> _load() async {
    final db = await DatabaseHelper().database;
    if (db == null) return [];
    return db.query('migration_issues', orderBy: 'id DESC');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Migration Data Review'),
      leading: BackButton(onPressed: () => context.pop()),
    ),
    body: FutureBuilder<List<Map<String, Object?>>>(
      future: _issues,
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return const Center(
            child: Text('Could not load migration findings.'),
          );
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final rows = snapshot.data!;
        if (rows.isEmpty)
          return const Center(child: Text('No migration duplicate findings.'));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final row = rows[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.warning_amber_rounded),
                title: Text(row['issue_type']?.toString() ?? 'Data issue'),
                subtitle: Text(row['issue_detail']?.toString() ?? ''),
              ),
            );
          },
        );
      },
    ),
  );
}
