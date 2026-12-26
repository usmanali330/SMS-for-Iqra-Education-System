import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/student_document_service.dart';

class PendingDocumentsScreen extends StatefulWidget {
  const PendingDocumentsScreen({super.key});
  @override
  State<PendingDocumentsScreen> createState() => _PendingDocumentsScreenState();
}

class _PendingDocumentsScreenState extends State<PendingDocumentsScreen> {
  late Future<List<Map<String, Object?>>> _report;
  String _query = '';
  String _documentFilter = 'All missing';
  int? _sortColumnIndex;
  bool _sortAscending = true;

  static const _documentFilters = [
    'All missing',
    'Form-B pending',
    'Father CNIC pending',
    'SLC pending',
  ];

  @override
  void initState() {
    super.initState();
    _report = StudentDocumentService().pendingReport();
  }

  List<Map<String, Object?>> _visibleRows(
    List<Map<String, Object?>> source,
  ) {
    final query = _query.trim().toLowerCase();
    final rows = source.where((row) {
      final matchesQuery = query.isEmpty ||
          [
            row['student_name'],
            row['public_student_id'],
            row['admission_no'],
            row['class_name'],
          ].any((value) => value?.toString().toLowerCase().contains(query) == true);
      final statusKey = switch (_documentFilter) {
        'Form-B pending' => 'form_b_status',
        'Father CNIC pending' => 'cnic_status',
        'SLC pending' => 'slc_status',
        _ => null,
      };
      return matchesQuery &&
          (statusKey == null || row[statusKey] == 'Pending');
    }).toList();
    if (_sortColumnIndex case final column?) {
      const keys = [
        'public_student_id',
        'admission_no',
        'student_name',
        'class_name',
        'form_b_status',
        'cnic_status',
        'slc_status',
      ];
      final key = keys[column];
      rows.sort((a, b) {
        final compared = (a[key]?.toString() ?? '').toLowerCase().compareTo(
          (b[key]?.toString() ?? '').toLowerCase(),
        );
        return _sortAscending ? compared : -compared;
      });
    }
    return rows;
  }

  Future<void> _export(List<Map<String, Object?>> rows) async {
    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Export student document report',
      fileName: 'student_document_status.csv',
      type: FileType.custom,
      allowedExtensions: const ['csv'],
      bytes: StudentDocumentService.documentReportCsvBytes(rows),
    );
    if (!mounted || path == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Report exported to $path')),
    );
  }

  void _sort(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });
  }

  Widget _statusCell(Object? value) {
    final status = value?.toString() ?? 'Pending';
    final color = status == 'Complete'
        ? Colors.green
        : status == 'Not Required'
        ? Colors.blueGrey
        : Colors.deepOrange;
    return Text(status, style: TextStyle(color: color));
  }

  Widget _buildReport(List<Map<String, Object?>> source) {
    final rows = _visibleRows(source);
    return RefreshIndicator(
      onRefresh: () async {
        final nextReport = StudentDocumentService().pendingReport();
        setState(() => _report = nextReport);
        await nextReport;
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 320,
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search name or ID',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<String>(
                  initialValue: _documentFilter,
                  decoration: const InputDecoration(
                    labelText: 'Missing document',
                    border: OutlineInputBorder(),
                  ),
                  items: _documentFilters
                      .map(
                        (filter) => DropdownMenuItem(
                          value: filter,
                          child: Text(filter),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(
                    () => _documentFilter = value ?? 'All missing',
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: rows.isEmpty ? null : () => _export(rows),
                icon: const Icon(Icons.download_outlined),
                label: const Text('Export CSV'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('${rows.length} students with pending documents'),
          const SizedBox(height: 8),
          if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('No pending documents match.')),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                sortColumnIndex: _sortColumnIndex,
                sortAscending: _sortAscending,
                columns: [
                  DataColumn(label: const Text('Student ID'), onSort: _sort),
                  DataColumn(label: const Text('Admission No'), onSort: _sort),
                  DataColumn(label: const Text('Student'), onSort: _sort),
                  DataColumn(label: const Text('Class'), onSort: _sort),
                  DataColumn(label: const Text('Form-B'), onSort: _sort),
                  DataColumn(label: const Text('Father CNIC'), onSort: _sort),
                  DataColumn(label: const Text('SLC'), onSort: _sort),
                ],
                rows: rows
                    .map(
                      (row) => DataRow(
                        cells: [
                          DataCell(Text(row['public_student_id']?.toString() ?? '-')),
                          DataCell(Text(row['admission_no']?.toString() ?? '-')),
                          DataCell(Text(row['student_name']?.toString() ?? '-')),
                          DataCell(Text(row['class_name']?.toString() ?? '-')),
                          DataCell(_statusCell(row['form_b_status'])),
                          DataCell(_statusCell(row['cnic_status'])),
                          DataCell(_statusCell(row['slc_status'])),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Pending Student Documents'),
      leading: BackButton(onPressed: () => context.pop()),
    ),
    body: FutureBuilder<List<Map<String, Object?>>>(
      future: _report,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Could not load the pending documents report.'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return _buildReport(snapshot.data!);
      },
    ),
  );
}
