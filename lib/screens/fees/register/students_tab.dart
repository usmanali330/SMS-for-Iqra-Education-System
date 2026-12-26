import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../repositories/fee_register_repository.dart';
import '../../../services/fee_register_math.dart';
import 'register_widgets.dart';

/// The Students sheet. Filtering on balance gives the defaulters list.
class StudentsTab extends StatefulWidget {
  final bool duesOnly;

  const StudentsTab({super.key, this.duesOnly = false});

  @override
  State<StudentsTab> createState() => _StudentsTabState();
}

class _StudentsTabState extends State<StudentsTab> {
  final _repository = FeeRegisterRepository();
  List<FeeStudent>? _students;
  String _query = '';
  String? _class;
  late bool _duesOnly = widget.duesOnly;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final students = await _repository.students();
    if (mounted) setState(() => _students = students);
  }

  Future<void> _edit(FeeStudent student) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) =>
          _StudentFeeDialog(repository: _repository, student: student),
    );
    if (saved != true || !mounted) return;
    await _load();
    if (mounted) await refreshFeeFigures(context);
  }

  Future<void> _setClassFee(List<FeeStudent> students) async {
    final count = await showDialog<int>(
      context: context,
      builder: (_) => _ClassFeeDialog(
        repository: _repository,
        students: students,
        initialClass: _class,
      ),
    );
    if (count == null || !mounted) return;
    await _load();
    if (mounted) showMessage(context, 'Monthly fee set for $count students');
  }

  @override
  Widget build(BuildContext context) {
    final all = _students;
    if (all == null) return const Center(child: CircularProgressIndicator());
    final classes = {for (final s in all) s.className}..remove('');
    final rows = all
        .where(
          (s) =>
              s.matches(_query) &&
              (_class == null || s.className == _class) &&
              (!_duesOnly || s.balance > 0),
        )
        .toList();
    if (_duesOnly) rows.sort((a, b) => b.balance.compareTo(a.balance));
    final due = rows.fold(0, (sum, s) => sum + (s.balance > 0 ? s.balance : 0));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 260,
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  labelText: 'Search admission no or name',
                  isDense: true,
                  prefixIcon: Icon(Icons.search, size: 18),
                ),
              ),
            ),
            SizedBox(
              width: 180,
              child: DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: _class,
                decoration: const InputDecoration(
                  labelText: 'Class',
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<String?>(child: Text('All classes')),
                  for (final name in classes)
                    DropdownMenuItem<String?>(value: name, child: Text(name)),
                ],
                onChanged: (v) => setState(() => _class = v),
              ),
            ),
            FilterChip(
              label: const Text('With balance only (defaulters)'),
              selected: _duesOnly,
              onSelected: (v) => setState(() => _duesOnly = v),
            ),
            FilledButton.icon(
              onPressed: classes.isEmpty ? null : () => _setClassFee(all),
              icon: const Icon(Icons.groups, size: 18),
              label: const Text('Set class fee'),
            ),
            Text('Students: ${rows.length} · Balance due: ${rupees(due)}'),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: FeeTable(
            columns: const [
              'Admission No',
              'Student Name',
              'Father Name',
              'Class',
              'Section',
              'Phone',
              'Admission Date',
              'Monthly Fee',
              'Transport',
              'Discount',
              'Opening Balance',
              'Status',
              'Total Billed',
              'Total Paid',
              'Balance',
              'Remarks',
              '',
            ],
            rowCount: rows.length,
            emptyText: 'No students found.',
            row: (i) {
              final s = rows[i];
              return DataRow(
                cells: [
                  DataCell(Text(s.admissionNo)),
                  DataCell(Text(s.name)),
                  DataCell(Text(s.fatherName)),
                  DataCell(Text(s.className)),
                  DataCell(Text(s.section)),
                  DataCell(Text(s.phone)),
                  DataCell(Text(dayLabel(s.admissionDate))),
                  DataCell(Text(rupees(s.monthlyFee))),
                  DataCell(Text(rupees(s.transportFee))),
                  DataCell(Text(rupees(s.discount))),
                  DataCell(Text(rupees(s.openingBalance))),
                  DataCell(Text(s.active ? 'Active' : 'Left')),
                  DataCell(Text(rupees(s.totalBilled))),
                  DataCell(Text(rupees(s.totalPaid))),
                  DataCell(
                    Text(
                      rupees(s.balance),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: s.balance > 0
                            ? Theme.of(context).colorScheme.error
                            : null,
                      ),
                    ),
                  ),
                  DataCell(Text(s.remarks)),
                  DataCell(
                    IconButton(
                      tooltip: 'Edit fee details',
                      icon: const Icon(Icons.edit, size: 18),
                      onPressed: () => _edit(s),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StudentFeeDialog extends StatefulWidget {
  final FeeRegisterRepository repository;
  final FeeStudent student;

  const _StudentFeeDialog({required this.repository, required this.student});

  @override
  State<_StudentFeeDialog> createState() => _StudentFeeDialogState();
}

class _StudentFeeDialogState extends State<_StudentFeeDialog> {
  String _text(int v) => v == 0 ? '' : '$v';

  late final _monthly = TextEditingController(
    text: _text(widget.student.monthlyFee),
  );
  late final _transport = TextEditingController(
    text: _text(widget.student.transportFee),
  );
  late final _discount = TextEditingController(
    text: _text(widget.student.discount),
  );
  late final _opening = TextEditingController(
    text: _text(widget.student.openingBalance),
  );
  late final _remarks = TextEditingController(text: widget.student.remarks);

  @override
  void dispose() {
    for (final c in [_monthly, _transport, _discount, _opening, _remarks]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    try {
      await widget.repository.saveStudentFee(
        studentId: widget.student.id,
        monthlyFee: amountOf(_monthly),
        transportFee: amountOf(_transport),
        discount: amountOf(_discount),
        openingBalance: amountOf(_opening),
        remarks: _remarks.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) showMessage(context, errorText(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.student;
    return AlertDialog(
      title: Text('${s.admissionNo} — ${s.name}'),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AmountField(label: 'Monthly Fee', controller: _monthly),
              AmountField(label: 'Transport (Monthly)', controller: _transport),
              AmountField(label: 'Monthly Discount', controller: _discount),
              AmountField(
                label: 'Opening Balance',
                controller: _opening,
                allowNegative: true,
              ),
              TextField(
                controller: _remarks,
                decoration: const InputDecoration(labelText: 'Remarks'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () {
                  final router = GoRouter.of(context);
                  Navigator.pop(context, false);
                  router.push('/students/edit/${s.id}');
                },
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const Text('Edit class, status and name'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

class _ClassFeeDialog extends StatefulWidget {
  final FeeRegisterRepository repository;
  final List<FeeStudent> students;
  final String? initialClass;

  const _ClassFeeDialog({
    required this.repository,
    required this.students,
    this.initialClass,
  });

  @override
  State<_ClassFeeDialog> createState() => _ClassFeeDialogState();
}

class _ClassFeeDialogState extends State<_ClassFeeDialog> {
  final _amount = TextEditingController();
  late String? _class = widget.initialClass;
  bool _onlyMissing = true;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _class;
    if (name == null) {
      showMessage(context, 'Select a class');
      return;
    }
    try {
      final count = await widget.repository.setClassMonthlyFee(
        className: name,
        monthlyFee: amountOf(_amount),
        onlyMissing: _onlyMissing,
      );
      if (mounted) Navigator.pop(context, count);
    } catch (error) {
      if (mounted) showMessage(context, errorText(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final classes = {for (final s in widget.students) s.className}..remove('');
    final inClass = widget.students.where(
      (s) => s.active && s.className == _class,
    );
    final withFee = inClass.where((s) => s.monthlyFee > 0).length;
    return AlertDialog(
      title: const Text('Set class monthly fee'),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _class,
                decoration: const InputDecoration(
                  labelText: 'Class (all sections)',
                  isDense: true,
                ),
                items: [
                  for (final name in classes)
                    DropdownMenuItem(value: name, child: Text(name)),
                ],
                onChanged: (v) => setState(() => _class = v),
              ),
              const SizedBox(height: 8),
              AmountField(label: 'Monthly Fee', controller: _amount),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('Only students without a monthly fee'),
                value: _onlyMissing,
                onChanged: (v) => setState(() => _onlyMissing = v ?? true),
              ),
              if (_class != null)
                Text(
                  'Active students: ${inClass.length} · '
                  'already have a fee: $withFee',
                ),
              const Text('Bills already added are not changed.'),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
