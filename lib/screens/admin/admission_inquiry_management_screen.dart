import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import '../../services/task_inquiry_service.dart';
import '../../services/admission_inquiry_report_service.dart';
import '../../services/pdf_output_service.dart';

class AdmissionInquiryManagementScreen extends StatefulWidget {
  const AdmissionInquiryManagementScreen({super.key});
  @override
  State<AdmissionInquiryManagementScreen> createState() =>
      _AdmissionInquiryManagementScreenState();
}

class _AdmissionInquiryManagementScreenState
    extends State<AdmissionInquiryManagementScreen> {
  final _service = TaskInquiryService();
  final _search = TextEditingController();
  List<Map<String, Object?>> _rows = [];
  Map<String, List<Map<String, Object?>>> _reports = {};
  String? _status;
  bool _loading = true;
  String? _error;
  static const _statuses = [
    'New',
    'Contacted',
    'Visit Scheduled',
    'Test',
    'Admitted',
    'Rejected',
    'Lost',
  ];
  String _date(DateTime date) => date.toIso8601String().substring(0, 10);
  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _rows = await _service.inquiries(query: _search.text, status: _status);
      _reports = await _service.inquiryReports();
    } catch (e) {
      _error = 'Could not load admission inquiries: $e';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _edit({Map<String, Object?>? row}) async {
    if (row?['converted_student_id'] != null) {
      _message('A converted inquiry cannot be edited.');
      return;
    }
    final form = GlobalKey<FormState>();
    final student = TextEditingController(
      text: row?['student_name'] as String? ?? '',
    );
    final father = TextEditingController(
      text: row?['father_name'] as String? ?? '',
    );
    final phone = TextEditingController(text: row?['phone'] as String? ?? '');
    final whatsapp = TextEditingController(
      text: row?['whatsapp'] as String? ?? '',
    );
    final wanted = TextEditingController(
      text: row?['class_wanted'] as String? ?? '',
    );
    final school = TextEditingController(
      text: row?['previous_school'] as String? ?? '',
    );
    final source = TextEditingController(text: row?['source'] as String? ?? '');
    final notes = TextEditingController(text: row?['notes'] as String? ?? '');
    var status = row?['status'] as String? ?? 'New';
    var date =
        DateTime.tryParse(row?['inquiry_date'] as String? ?? '') ??
        DateTime.now();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: Text(row == null ? 'New admission inquiry' : 'Edit inquiry'),
          content: SizedBox(
            width: 480,
            child: Form(
              key: form,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: student,
                      decoration: const InputDecoration(
                        labelText: 'Student name',
                      ),
                      validator: _required,
                    ),
                    TextFormField(
                      controller: father,
                      decoration: const InputDecoration(
                        labelText: 'Father name',
                      ),
                      validator: _required,
                    ),
                    TextFormField(
                      controller: phone,
                      decoration: const InputDecoration(labelText: 'Phone'),
                      keyboardType: TextInputType.phone,
                    ),
                    TextFormField(
                      controller: whatsapp,
                      decoration: const InputDecoration(labelText: 'WhatsApp'),
                      keyboardType: TextInputType.phone,
                    ),
                    TextFormField(
                      controller: wanted,
                      decoration: const InputDecoration(
                        labelText: 'Class wanted',
                      ),
                      validator: _required,
                    ),
                    TextFormField(
                      controller: school,
                      decoration: const InputDecoration(
                        labelText: 'Previous school',
                      ),
                    ),
                    TextFormField(
                      controller: source,
                      decoration: const InputDecoration(
                        labelText: 'Source (e.g. referral, walk-in)',
                      ),
                      validator: _required,
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Inquiry date'),
                      subtitle: Text(_date(date)),
                      trailing: const Icon(Icons.calendar_month),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: date,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) refresh(() => date = picked);
                      },
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: _statuses
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) => refresh(() => status = v ?? status),
                    ),
                    TextFormField(
                      controller: notes,
                      decoration: const InputDecoration(labelText: 'Notes'),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) Navigator.pop(ctx, true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;
    try {
      await _service.saveInquiry({
        'student_name': student.text.trim(),
        'father_name': father.text.trim(),
        'phone': phone.text.trim(),
        'whatsapp': whatsapp.text.trim(),
        'class_wanted': wanted.text.trim(),
        'previous_school': school.text.trim(),
        'source': source.text.trim(),
        'inquiry_date': _date(date),
        'notes': notes.text.trim(),
        'status': status,
        'next_follow_up_date': row?['next_follow_up_date'],
      }, id: (row?['id'] as num?)?.toInt());
      await _load();
    } catch (e) {
      _message('Could not save inquiry: $e');
    }
  }

  Future<void> _export() async {
    try {
      await PdfOutputService.previewThenDownload(
        await AdmissionInquiryReportService.pdf(_rows),
        'Admission_Inquiry_Report.pdf',
      );
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Save inquiry CSV',
        fileName: 'admission_inquiries.csv',
        type: FileType.custom,
        allowedExtensions: const ['csv'],
        bytes: AdmissionInquiryReportService.csvBytes(_rows),
      );
      if (path != null && mounted) _message('CSV saved to $path');
    } catch (e) {
      if (mounted) _message('Could not export inquiry report: $e');
    }
  }

  String? _required(String? v) =>
      v == null || v.trim().isEmpty ? 'Required' : null;

  Future<void> _followup(Map<String, Object?> inquiry) async {
    final id = (inquiry['id'] as num).toInt();
    final notes = TextEditingController();
    var date = DateTime.now();
    DateTime? next;
    var history = await _service.followups(id);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: Text('Follow-up history · ${inquiry['student_name']}'),
          content: SizedBox(
            width: 480,
            height: 450,
            child: Column(
              children: [
                Expanded(
                  child: history.isEmpty
                      ? const Center(child: Text('No follow-ups recorded.'))
                      : ListView(
                          children: history
                              .map(
                                (h) => ListTile(
                                  leading: const Icon(Icons.history),
                                  title: Text(h['notes'] as String),
                                  subtitle: Text(
                                    '${h['follow_up_date']}${h['next_follow_up_date'] == null ? '' : ' · Next: ${h['next_follow_up_date']}'}',
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                ),
                const Divider(),
                TextField(
                  controller: notes,
                  decoration: const InputDecoration(labelText: 'Contact notes'),
                  maxLines: 2,
                ),
                Wrap(
                  children: [
                    TextButton(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate: date,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (d != null) refresh(() => date = d);
                      },
                      child: Text('Follow-up: ${_date(date)}'),
                    ),
                    TextButton(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate:
                              next ??
                              DateTime.now().add(const Duration(days: 1)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        if (d != null) refresh(() => next = d);
                      },
                      child: Text(
                        next == null
                            ? 'Set next follow-up'
                            : 'Next: ${_date(next!)}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () async {
                if (notes.text.trim().isEmpty) return;
                try {
                  await _service.addFollowup(
                    id,
                    notes.text.trim(),
                    _date(date),
                    next == null ? null : _date(next!),
                  );
                  history = await _service.followups(id);
                  notes.clear();
                  await _load();
                  refresh(() {});
                } catch (e) {
                  _message('Could not save follow-up: $e');
                }
              },
              child: const Text('Add follow-up'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reportSection() {
    const labels = {
      'status': 'Inquiries by status',
      'source': 'Inquiries by source',
      'class_wanted': 'Inquiries by class',
    };
    return ExpansionTile(
      title: const Text('Inquiry reports'),
      leading: const Icon(Icons.bar_chart),
      children: [
        for (final key in labels.keys)
          ExpansionTile(
            title: Text(labels[key]!),
            children: (_reports[key] ?? []).isEmpty
                ? [const ListTile(title: Text('No inquiry data yet.'))]
                : (_reports[key]!)
                      .map(
                        (r) => ListTile(
                          title: Text('${r['label'] ?? 'Unspecified'}'),
                          trailing: Text('${r['total']}'),
                        ),
                      )
                      .toList(),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Admission Inquiries')),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error!),
                TextButton(onPressed: _load, child: const Text('Retry')),
              ],
            ),
          )
        : Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 260,
                      child: TextField(
                        controller: _search,
                        decoration: const InputDecoration(
                          labelText: 'Search inquiries',
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (_) => _load(),
                      ),
                    ),
                    DropdownButton<String?>(
                      value: _status,
                      hint: const Text('All statuses'),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All statuses'),
                        ),
                        ..._statuses.map(
                          (s) => DropdownMenuItem<String?>(
                            value: s,
                            child: Text(s),
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        _status = v;
                        _load();
                      },
                    ),
                    OutlinedButton.icon(
                      onPressed: _export,
                      icon: const Icon(Icons.file_download),
                      label: const Text('Print / Export'),
                    ),
                    FilledButton.icon(
                      onPressed: () => _edit(),
                      icon: const Icon(Icons.add),
                      label: const Text('Add inquiry'),
                    ),
                  ],
                ),
              ),
              _reportSection(),
              Expanded(
                child: _rows.isEmpty
                    ? const Center(
                        child: Text(
                          'No admission inquiries match these filters.',
                        ),
                      )
                    : ListView(
                        children: _rows.map((r) {
                          final converted = r['converted_student_id'] != null;
                          return Card(
                            child: ListTile(
                              isThreeLine: true,
                              leading: Icon(
                                converted
                                    ? Icons.how_to_reg
                                    : Icons.person_search,
                              ),
                              title: Text(
                                '${r['student_name']} · ${r['class_wanted']}',
                              ),
                              subtitle: Text(
                                'Father: ${r['father_name']} · ${r['phone'] ?? 'No phone'}\n${r['status']} · ${r['source']} · ${r['inquiry_date']}${r['next_follow_up_date'] == null ? '' : '\nFollow-up due: ${r['next_follow_up_date']}'}',
                              ),
                              onTap: () => _edit(row: r),
                              trailing: PopupMenuButton<String>(
                                onSelected: (v) async {
                                  if (v == 'edit') await _edit(row: r);
                                  if (v == 'followup') await _followup(r);
                                  if (!mounted) return;
                                  if (v == 'convert') {
                                    if (converted) {
                                      _message(
                                        'This inquiry has already been converted.',
                                      );
                                      return;
                                    }
                                    context.push(
                                      '/students/add?from=administrator&inquiry=${r['id']}',
                                    );
                                  }
                                },
                                itemBuilder: (_) => [
                                  if (!converted)
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                  const PopupMenuItem(
                                    value: 'followup',
                                    child: Text('Follow-up history'),
                                  ),
                                  if (!converted)
                                    const PopupMenuItem(
                                      value: 'convert',
                                      child: Text('Convert to Admission'),
                                    ),
                                  if (converted)
                                    const PopupMenuItem(
                                      value: 'edit',
                                      enabled: false,
                                      child: Text('Already converted'),
                                    ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _edit(),
      icon: const Icon(Icons.add),
      label: const Text('Inquiry'),
    ),
  );
}
