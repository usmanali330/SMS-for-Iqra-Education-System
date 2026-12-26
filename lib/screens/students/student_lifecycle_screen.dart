import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';

import '../../providers/providers.dart';
import '../../repositories/student_lifecycle_repository.dart';
import '../../services/pdf_output_service.dart';
import '../../services/school_leaving_certificate_pdf_service.dart';

class StudentLifecycleScreen extends StatefulWidget {
  const StudentLifecycleScreen({super.key});

  @override
  State<StudentLifecycleScreen> createState() => _StudentLifecycleScreenState();
}

class _StudentLifecycleScreenState extends State<StudentLifecycleScreen>
    with SingleTickerProviderStateMixin {
  final _repository = StudentLifecycleRepository();
  final _searchController = TextEditingController();
  final _reportYearController = TextEditingController(
    text: DateTime.now().year.toString(),
  );
  late final TabController _tabs;
  List<Map<String, Object?>> _withdrawals = [];
  List<Map<String, Object?>> _slcs = [];
  List<Map<String, Object?>> _classes = [];
  Map<String, Object?> _report = {};
  String? _statusFilter;
  int? _classFilter;
  bool _loading = true;
  String? _error;

  static const _reasons = [
    'Parents Transferred',
    'Financial Problems',
    'Change of Residence',
    "Parent's Personal Decision",
    'Long Absence',
    'Other',
  ];
  static const _statuses = ['Pending', 'Approved', 'Rejected', 'Completed'];
  static const _conducts = ['Good', 'Satisfactory', 'Excellent', 'Other'];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _tabs.addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await context.read<SchoolSettingsProvider>().loadSettings();
      if (mounted) await _load();
    });
  }

  @override
  void dispose() {
    _tabs.removeListener(_onTabChanged);
    _tabs.dispose();
    _searchController.dispose();
    _reportYearController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await Future.wait([
        _repository.withdrawals(
          status: _statusFilter,
          classId: _classFilter,
          query: _searchController.text,
        ),
        _repository.slcRecords(query: _searchController.text),
        _repository.classes(),
        _repository.withdrawalReport(
          year: int.tryParse(_reportYearController.text) ?? DateTime.now().year,
          classId: _classFilter,
        ),
      ]);
      _withdrawals = result[0] as List<Map<String, Object?>>;
      _slcs = result[1] as List<Map<String, Object?>>;
      _classes = result[2] as List<Map<String, Object?>>;
      _report = result[3] as Map<String, Object?>;
    } catch (error) {
      _error = 'Could not load student lifecycle records: $error';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _text(Object? value) => value?.toString().trim() ?? '';

  String _className(Object? id) {
    for (final row in _classes) {
      if (row['id'] == id) return _text(row['class_name']);
    }
    return '';
  }

  Future<void> _createWithdrawal() async {
    final students = await _repository.activeStudents();
    if (!mounted) return;
    if (students.isEmpty || _classes.isEmpty) {
      _message('Add an active student and at least one class first.');
      return;
    }
    int? selectedStudentId;
    int? selectedClassId;
    DateTime date = DateTime.now();
    var reason = _reasons.first;
    final otherReason = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) {
          final selected = students.where(
            (row) => row['id'] == selectedStudentId,
          );
          final student = selected.isEmpty ? null : selected.first;
          selectedClassId ??= student?['class_id'] as int?;
          return AlertDialog(
            title: const Text('New student withdrawal'),
            content: SizedBox(
              width: 580,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<int>(
                        value: selectedStudentId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Student',
                          border: OutlineInputBorder(),
                        ),
                        items: students
                            .map(
                              (row) => DropdownMenuItem(
                                value: row['id'] as int,
                                child: Text(
                                  '${_text(row['first_name'])} ${_text(row['last_name'])} — ${_text(row['admission_no'])}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => refresh(() {
                          selectedStudentId = value;
                          final current = students.firstWhere(
                            (row) => row['id'] == value,
                          );
                          selectedClassId = current['class_id'] as int?;
                        }),
                        validator: (value) =>
                            value == null ? 'Select a student' : null,
                      ),
                      if (student != null) ...[
                        const SizedBox(height: 12),
                        _studentSummary(student),
                      ],
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        value: selectedClassId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Class from which withdrawn',
                          border: OutlineInputBorder(),
                        ),
                        items: _classes
                            .map(
                              (row) => DropdownMenuItem(
                                value: row['id'] as int,
                                child: Text(_text(row['class_name'])),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            refresh(() => selectedClassId = value),
                        validator: (value) =>
                            value == null ? 'Select the withdrawn class' : null,
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.calendar_today),
                          label: Text('Withdrawal date: ${_date(date)}'),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: dialogContext,
                              initialDate: date,
                              firstDate: DateTime(1950),
                              lastDate: DateTime(2200),
                            );
                            if (picked != null) refresh(() => date = picked);
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: reason,
                        decoration: const InputDecoration(
                          labelText: 'Withdrawal reason',
                          border: OutlineInputBorder(),
                        ),
                        items: _reasons
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            refresh(() => reason = value ?? _reasons.first),
                      ),
                      if (reason == 'Other') ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: otherReason,
                          decoration: const InputDecoration(
                            labelText: 'Other reason details',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 2,
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Enter the reason details'
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                child: const Text('Save pending request'),
              ),
            ],
          );
        },
      ),
    );
    if (saved == true && selectedStudentId != null && selectedClassId != null) {
      try {
        await _repository.createWithdrawal(
          studentId: selectedStudentId!,
          withdrawnClassId: selectedClassId!,
          withdrawalDate: date,
          reason: reason,
          otherReason: otherReason.text,
        );
        _message('Withdrawal request saved as Pending.');
        await _load();
      } catch (error) {
        _message('Could not save withdrawal: $error');
      }
    }
    otherReason.dispose();
  }

  Widget _studentSummary(Map<String, Object?> student) {
    final admittedClass = _className(student['admitted_class_id']);
    final rows = <String, String>{
      'Admission No.': _text(student['admission_no']),
      'Student ID / Serial No.': _text(student['student_id']),
      'Father': _text(student['father_name']),
      'Student B-Form': _text(student['student_form_b']),
      "Father's CNIC": _text(student['father_nic']),
      'Date of birth': _text(student['date_of_birth']),
      'Current class': _text(student['class_name']),
      'Admitted class': admittedClass,
      'Address': _text(student['address']),
      'Arrears due': _text(student['arrears_due']),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Wrap(
        spacing: 18,
        runSpacing: 8,
        children: rows.entries
            .map(
              (entry) => SizedBox(
                width: 250,
                child: Text(
                  '${entry.key}: ${entry.value.isEmpty ? '—' : entry.value}',
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Future<void> _reviewWithdrawal(
    Map<String, Object?> row,
    String status,
  ) async {
    final settings = context.read<SchoolSettingsProvider>();
    var reviewer = settings.principalName.trim();
    if (status == 'Approved' && reviewer.isEmpty) {
      final principalController = TextEditingController(
        text: context.read<UserProvider>().currentUser?.name ?? '',
      );
      final principalForm = GlobalKey<FormState>();
      final enteredPrincipal = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Principal approval'),
          content: Form(
            key: principalForm,
            child: TextFormField(
              controller: principalController,
              decoration: const InputDecoration(
                labelText: 'Approving principal',
              ),
              validator: _required,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (principalForm.currentState!.validate()) {
                  Navigator.pop(dialogContext, principalController.text.trim());
                }
              },
              child: const Text('Approve'),
            ),
          ],
        ),
      );
      principalController.dispose();
      if (enteredPrincipal == null) return;
      reviewer = enteredPrincipal;
    }
    if (reviewer.isEmpty) {
      reviewer =
          context.read<UserProvider>().currentUser?.name ??
          'School Administrator';
    }
    final reasonController = TextEditingController();
    if (status == 'Rejected') {
      final reason = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Reject withdrawal'),
          content: TextField(
            controller: reasonController,
            decoration: const InputDecoration(
              labelText: 'Rejection reason',
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, reasonController.text.trim()),
              child: const Text('Reject'),
            ),
          ],
        ),
      );
      if (reason == null) {
        reasonController.dispose();
        return;
      }
      reasonController.text = reason;
    }
    try {
      await _repository.setWithdrawalStatus(
        id: row['id'] as int,
        status: status,
        approvedBy: reviewer,
        rejectionReason: reasonController.text,
      );
      _message('Withdrawal marked $status.');
      await _load();
    } catch (error) {
      _message('Could not update withdrawal: $error');
    } finally {
      reasonController.dispose();
    }
  }

  Future<void> _issueSlc(
    Map<String, Object?> withdrawal, {
    int? duplicateOf,
  }) async {
    final settings = context.read<SchoolSettingsProvider>();
    if (settings.schoolStampBytes == null ||
        settings.schoolStampBytes!.isEmpty) {
      _message(
        'Add the official school stamp in Settings before issuing an SLC.',
      );
      return;
    }
    final principal = TextEditingController(text: settings.principalName);
    final otherConduct = TextEditingController();
    final issuedBy = TextEditingController(
      text:
          context.read<UserProvider>().currentUser?.name ??
          (settings.principalName.isEmpty
              ? 'School Administrator'
              : settings.principalName),
    );
    var conduct = 'Good';
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          title: Text(
            duplicateOf == null
                ? 'Issue School Leaving Certificate'
                : 'Issue duplicate SLC',
          ),
          content: SizedBox(
            width: 460,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: principal,
                    decoration: const InputDecoration(
                      labelText: "Principal's signature name",
                    ),
                    validator: _required,
                  ),
                  TextFormField(
                    controller: issuedBy,
                    decoration: const InputDecoration(labelText: 'Issued by'),
                    validator: _required,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: conduct,
                    decoration: const InputDecoration(labelText: 'Conduct'),
                    items: _conducts
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        refresh(() => conduct = value ?? 'Good'),
                  ),
                  if (conduct == 'Other') ...[
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: otherConduct,
                      decoration: const InputDecoration(
                        labelText: 'Other conduct details',
                      ),
                      validator: _required,
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Issue SLC'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      try {
        final id = await _repository.issueSlc(
          withdrawalId: withdrawal['id'] as int,
          registrationNo: settings.registrationNo.isEmpty
              ? 'PSRA-MKD-00001422-19'
              : settings.registrationNo,
          principalName: principal.text,
          issuedBy: issuedBy.text,
          conduct: conduct == 'Other'
              ? 'Other: ${otherConduct.text.trim()}'
              : conduct,
          reason: _text(withdrawal['reason']) == 'Other'
              ? _text(withdrawal['reason_other'])
              : _text(withdrawal['reason']),
          duplicateOfId: duplicateOf,
        );
        await _load();
        final record = await _repository.slcById(id);
        if (record == null)
          throw StateError('The issued SLC could not be loaded.');
        await _printSlc(record, download: false, logReprint: false);
      } catch (error) {
        _message('Could not issue SLC: $error');
      }
    }
    principal.dispose();
    otherConduct.dispose();
    issuedBy.dispose();
  }

  Future<void> _printSlc(
    Map<String, Object?> record, {
    required bool download,
    required bool logReprint,
  }) async {
    final settings = context.read<SchoolSettingsProvider>();
    final stamp = settings.schoolStampBytes;
    if (stamp == null || stamp.isEmpty) {
      _message('The configured school stamp is not available.');
      return;
    }
    try {
      final bytes = await SchoolLeavingCertificatePdfService.build(
        record: record,
        schoolName: settings.documentSchoolName,
        schoolAddress: settings.schoolAddress,
        principalName: settings.principalName,
        stampBytes: stamp,
        logoBytes: settings.schoolLogoBytes,
      );
      final name =
          '${_text(record['slc_number']).replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}.pdf';
      if (download) {
        final result = await PdfOutputService.download(bytes, name);
        if (!mounted) return;
        if (result == null) {
          _message('Download cancelled.');
        } else {
          PdfOutputService.showSavedSnackBar(context, result);
          if (logReprint) {
            await _repository.recordSlcAction(
              slcId: record['id'] as int,
              action: 'Reprinted',
              actionBy: settings.principalName.isEmpty
                  ? 'School Administrator'
                  : settings.principalName,
              notes: 'PDF downloaded',
            );
            await _load();
          }
        }
      } else {
        await PdfOutputService.preview(bytes, name, format: PdfPageFormat.a4);
        if (logReprint) {
          await _repository.recordSlcAction(
            slcId: record['id'] as int,
            action: 'Reprinted',
            actionBy: settings.principalName.isEmpty
                ? 'School Administrator'
                : settings.principalName,
            notes: 'Certificate sent to print preview',
          );
          await _load();
        }
      }
    } catch (error) {
      _message('Could not print/download SLC: $error');
    }
  }

  Future<void> _slcHistory(Map<String, Object?> record) async {
    final history = await _repository.slcHistory(record['id'] as int);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('History — ${_text(record['slc_number'])}'),
        content: SizedBox(
          width: 420,
          child: ListView(
            shrinkWrap: true,
            children: history
                .map(
                  (entry) => ListTile(
                    title: Text(_text(entry['action'])),
                    subtitle: Text(
                      '${_text(entry['action_at'])}\nBy ${_text(entry['action_by'])}${_text(entry['notes']).isEmpty ? '' : '\n${_text(entry['notes'])}'}',
                    ),
                    isThreeLine: _text(entry['notes']).isNotEmpty,
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelSlc(Map<String, Object?> record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel SLC?'),
        content: Text(
          'SLC ${_text(record['slc_number'])} will be marked cancelled. The certificate record will be retained.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel SLC'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final settings = context.read<SchoolSettingsProvider>();
    try {
      await _repository.recordSlcAction(
        slcId: record['id'] as int,
        action: 'Cancelled',
        actionBy: settings.principalName.isEmpty
            ? 'School Administrator'
            : settings.principalName,
      );
      await _load();
    } catch (error) {
      _message('Could not cancel SLC: $error');
    }
  }

  Future<void> _showReport() async {
    final year = int.tryParse(_reportYearController.text);
    if (year == null || year < 1900 || year > 2200) {
      _message('Enter a valid report year.');
      return;
    }
    await _load();
  }

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Withdrawal & SLC'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/students'),
          tooltip: 'Back to students',
        ),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Withdrawals', icon: Icon(Icons.person_remove_outlined)),
            Tab(
              text: 'SLC Records',
              icon: Icon(Icons.card_membership_outlined),
            ),
            Tab(text: 'Reports', icon: Icon(Icons.analytics_outlined)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _loading ? null : _load,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _load, child: const Text('Retry')),
                ],
              ),
            )
          : TabBarView(
              controller: _tabs,
              children: [_withdrawalsTab(), _slcsTab(), _reportsTab()],
            ),
      floatingActionButton: _tabs.index == 0
          ? FloatingActionButton.extended(
              onPressed: _loading ? null : _createWithdrawal,
              icon: const Icon(Icons.add),
              label: const Text('New withdrawal'),
            )
          : null,
    );
  }

  Widget _filters() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    child: Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 280,
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Search name, admission no. or SLC no.',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: () {
                  _searchController.clear();
                  _load();
                },
                icon: const Icon(Icons.clear),
              ),
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _load(),
          ),
        ),
        SizedBox(
          width: 180,
          child: DropdownButtonFormField<String?>(
            value: _statusFilter,
            decoration: const InputDecoration(
              labelText: 'Withdrawal status',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('All statuses'),
              ),
              ..._statuses.map(
                (status) => DropdownMenuItem<String?>(
                  value: status,
                  child: Text(status),
                ),
              ),
            ],
            onChanged: (value) {
              _statusFilter = value;
              _load();
            },
          ),
        ),
        SizedBox(
          width: 180,
          child: DropdownButtonFormField<int?>(
            value: _classFilter,
            decoration: const InputDecoration(
              labelText: 'Class',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('All classes'),
              ),
              ..._classes.map(
                (row) => DropdownMenuItem<int?>(
                  value: row['id'] as int,
                  child: Text(_text(row['class_name'])),
                ),
              ),
            ],
            onChanged: (value) {
              _classFilter = value;
              _load();
            },
          ),
        ),
      ],
    ),
  );

  Widget _withdrawalsTab() => Column(
    children: [
      _filters(),
      Expanded(
        child: _withdrawals.isEmpty
            ? const Center(child: Text('No withdrawal records found.'))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                itemCount: _withdrawals.length,
                itemBuilder: (context, index) =>
                    _withdrawalCard(_withdrawals[index]),
              ),
      ),
    ],
  );

  Widget _withdrawalCard(Map<String, Object?> row) {
    final status = _text(row['status']);
    final reason = _text(row['reason']) == 'Other'
        ? _text(row['reason_other'])
        : _text(row['reason']);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _text(row['student_name']),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Chip(label: Text(status)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Admission: ${_text(row['admission_no'])}  •  Student ID: ${_text(row['student_serial'])}  •  Father: ${_text(row['father_name'])}',
            ),
            Text(
              'Admitted class: ${_text(row['admitted_class_name'])}  •  Withdrawn from: ${_text(row['withdrawn_class_name'])}',
            ),
            Text(
              'Date: ${_text(row['withdrawal_date'])}  •  Reason: $reason  •  Arrears: ${_text(row['arrears_due'])}',
            ),
            if (_text(row['approved_by']).isNotEmpty)
              Text('Reviewed by ${_text(row['approved_by'])}'),
            if (_text(row['rejected_by']).isNotEmpty)
              Text('Rejected by ${_text(row['rejected_by'])}'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (status == 'Pending') ...[
                  FilledButton.tonal(
                    onPressed: () => _reviewWithdrawal(row, 'Approved'),
                    child: const Text('Approve'),
                  ),
                  OutlinedButton(
                    onPressed: () => _reviewWithdrawal(row, 'Rejected'),
                    child: const Text('Reject'),
                  ),
                ],
                if (status == 'Approved')
                  FilledButton(
                    onPressed: () => _reviewWithdrawal(row, 'Completed'),
                    child: const Text('Complete withdrawal'),
                  ),
                if (status == 'Completed')
                  OutlinedButton.icon(
                    onPressed: () => context.go(
                      '/students/edit/${row['student_id']}?re_admit=1',
                    ),
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Re-admit'),
                  ),
                if (status == 'Completed')
                  OutlinedButton.icon(
                    onPressed: () => _issueSlc(row),
                    icon: const Icon(Icons.card_membership),
                    label: const Text('Issue SLC'),
                  ),
                if (status == 'Rejected' &&
                    _text(row['rejection_reason']).isNotEmpty)
                  Text('Rejected: ${_text(row['rejection_reason'])}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _slcsTab() => Column(
    children: [
      _filters(),
      Expanded(
        child: _slcs.isEmpty
            ? const Center(child: Text('No SLC records found.'))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: _slcs.length,
                itemBuilder: (context, index) => _slcCard(_slcs[index]),
              ),
      ),
    ],
  );

  Widget _slcCard(Map<String, Object?> record) {
    final status = _text(record['status']);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(
          '${_text(record['slc_number'])} — ${_text(record['student_name'])}',
        ),
        subtitle: Text(
          'Admission: ${_text(record['admission_no'])}  •  Issued: ${_text(record['issue_date'])}  •  $status',
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (action) async {
            if (action == 'print') {
              await _printSlc(record, download: false, logReprint: true);
            } else if (action == 'download') {
              await _printSlc(record, download: true, logReprint: true);
            } else if (action == 'history') {
              await _slcHistory(record);
            } else if (action == 'duplicate') {
              final withdrawal = await _repository.withdrawalById(
                record['withdrawal_id'] as int,
              );
              if (withdrawal != null) {
                await _issueSlc(withdrawal, duplicateOf: record['id'] as int);
              }
            } else if (action == 'cancel') {
              await _cancelSlc(record);
            }
          },
          itemBuilder: (context) => [
            if (status == 'Issued') ...[
              const PopupMenuItem(
                value: 'print',
                child: Text('Print / reprint'),
              ),
              const PopupMenuItem(
                value: 'download',
                child: Text('Download PDF'),
              ),
              const PopupMenuItem(
                value: 'duplicate',
                child: Text('Issue duplicate'),
              ),
              const PopupMenuItem(value: 'cancel', child: Text('Cancel SLC')),
            ],
            const PopupMenuItem(
              value: 'history',
              child: Text('Reprint / issue history'),
            ),
          ],
        ),
        onTap: () => _showVerification(record),
      ),
    );
  }

  Future<void> _showVerification(Map<String, Object?> record) async {
    final verified = await _repository.verifySlc(_text(record['slc_number']));
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('SLC verification'),
        content: Text(
          verified == null
              ? 'Certificate not found.'
              : 'Verified record: ${_text(verified['slc_number'])}\nStudent: ${_text(verified['student_name'])}\nAdmission No: ${_text(verified['admission_no'])}\nIssue date: ${_text(verified['issue_date'])}\nStatus: ${_text(verified['status'])}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _reportsTab() {
    final totals = (_report['totals'] as Map<String, Object?>?) ?? {};
    final reasons = (_report['reasons'] as List<Map<String, Object?>>?) ?? [];
    final byClass = (_report['classes'] as List<Map<String, Object?>>?) ?? [];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 150,
              child: TextField(
                controller: _reportYearController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Report year',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _showReport(),
              ),
            ),
            FilledButton.icon(
              onPressed: _showReport,
              icon: const Icon(Icons.refresh),
              label: const Text('Generate report'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _totalCard('Total', totals['total']),
            _totalCard('Pending', totals['pending']),
            _totalCard('Approved', totals['approved']),
            _totalCard('Rejected', totals['rejected']),
            _totalCard('Completed', totals['completed']),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Withdrawal reasons',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        ...reasons.map(
          (row) => ListTile(
            title: Text(_text(row['reason'])),
            trailing: Text(_text(row['count'])),
          ),
        ),
        const Divider(),
        Text(
          'Class-wise withdrawals',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        ...byClass.map(
          (row) => ListTile(
            title: Text(_text(row['class_name'])),
            trailing: Text(_text(row['count'])),
          ),
        ),
      ],
    );
  }

  Widget _totalCard(String label, Object? value) => SizedBox(
    width: 150,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Text(label),
            const SizedBox(height: 4),
            Text(
              _text(value).isEmpty ? '0' : _text(value),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
      ),
    ),
  );
}
