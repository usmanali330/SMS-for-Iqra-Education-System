import 'package:flutter/material.dart';

import '../../../repositories/fee_register_repository.dart';
import '../../../services/fee_register_math.dart';
import 'register_widgets.dart';

/// The Monthly Bills sheet: preview every active student, then add the month.
class MonthlyBillsTab extends StatefulWidget {
  const MonthlyBillsTab({super.key});

  @override
  State<MonthlyBillsTab> createState() => _MonthlyBillsTabState();
}

class _MonthlyBillsTabState extends State<MonthlyBillsTab> {
  final _repository = FeeRegisterRepository();
  String _month = monthKey(DateTime.now());
  late String _billDate = '$_month-01';
  List<MonthlyBillDraft>? _drafts;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final month = _month;
    final drafts = await _repository.monthlyDrafts(month);
    if (mounted && month == _month) setState(() => _drafts = drafts);
  }

  Future<void> _add() async {
    setState(() => _busy = true);
    try {
      final count = await _repository.addMonthlyBills(
        month: _month,
        billDate: _billDate,
      );
      await _load();
      if (!mounted) return;
      showMessage(context, '$count students billed for ${monthLabel(_month)}');
      await refreshFeeFigures(context);
    } catch (error) {
      if (mounted) showMessage(context, errorText(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final drafts = _drafts;
    final pending =
        drafts?.where((d) => !d.alreadyAdded).toList() ??
        const <MonthlyBillDraft>[];
    final noFee = pending.where((d) => d.student.monthlyFee == 0).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MonthField(
              label: 'Month',
              month: _month,
              onChanged: (m) {
                setState(() {
                  _month = m;
                  _billDate = '$m-01';
                  _drafts = null;
                });
                _load();
              },
            ),
            DateField(
              label: 'Bill Date',
              value: _billDate,
              onChanged: (v) => setState(() => _billDate = v),
            ),
            FilledButton.icon(
              onPressed: _busy || pending.isEmpty ? null : _add,
              icon: const Icon(Icons.playlist_add),
              label: Text('Add to Bills (${pending.length})'),
            ),
            if (drafts != null)
              Text(
                'Active students: ${drafts.length}'
                '${pending.isEmpty && drafts.isNotEmpty ? ' · ALREADY ADDED' : ''}'
                '${noFee > 0 ? ' · $noFee without a monthly fee' : ''}',
              ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: drafts == null
              ? const Center(child: CircularProgressIndicator())
              : FeeTable(
                  key: ValueKey(_month),
                  columns: const [
                    'Admission No',
                    'Student Name',
                    'Class',
                    'Monthly Fee',
                    'Transport',
                    'Discount',
                    'Total',
                    'Check',
                  ],
                  rowCount: drafts.length,
                  emptyText: 'No active students.',
                  row: (i) {
                    final s = drafts[i].student;
                    return DataRow(
                      cells: [
                        DataCell(Text(s.admissionNo)),
                        DataCell(Text(s.name)),
                        DataCell(Text(s.classLabel)),
                        DataCell(Text(rupees(s.monthlyFee))),
                        DataCell(Text(rupees(s.transportFee))),
                        DataCell(Text(rupees(s.discount))),
                        DataCell(
                          Text(
                            rupees(s.monthlyFee + s.transportFee - s.discount),
                          ),
                        ),
                        DataCell(
                          Text(drafts[i].alreadyAdded ? 'ALREADY ADDED' : 'OK'),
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

/// The Bills sheet: one row per student per month.
class BillsTab extends StatefulWidget {
  const BillsTab({super.key});

  @override
  State<BillsTab> createState() => _BillsTabState();
}

class _BillsTabState extends State<BillsTab> {
  final _repository = FeeRegisterRepository();
  String _month = monthKey(DateTime.now());
  String _query = '';
  List<FeeBill>? _bills;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final month = _month;
    final bills = await _repository.bills(month: month);
    if (mounted && month == _month) setState(() => _bills = bills);
  }

  Future<void> _reload() async {
    await _load();
    if (mounted) await refreshFeeFigures(context);
  }

  Future<void> _edit([FeeBill? bill]) async {
    final students = await _repository.students();
    if (!mounted) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _BillDialog(
        repository: _repository,
        students: students,
        month: bill?.month ?? _month,
        bill: bill,
      ),
    );
    if (saved == true && mounted) await _reload();
  }

  Future<void> _delete(FeeBill bill) async {
    final ok = await confirm(
      context,
      title: 'Delete bill row',
      message:
          'Delete the ${monthLabel(bill.month)} bill of ${bill.studentName} '
          '(${rupees(bill.heads.total)})? This cannot be undone.',
      action: 'Delete',
    );
    if (!ok) return;
    await _repository.deleteBill(bill.id);
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final term = _query.trim().toLowerCase();
    final rows =
        _bills
            ?.where(
              (b) =>
                  term.isEmpty ||
                  b.admissionNo.toLowerCase().contains(term) ||
                  b.studentName.toLowerCase().contains(term),
            )
            .toList() ??
        const <FeeBill>[];
    final total = rows.fold(0, (sum, b) => sum + b.heads.total);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MonthField(
              label: 'Month',
              month: _month,
              onChanged: (m) {
                setState(() {
                  _month = m;
                  _bills = null;
                });
                _load();
              },
            ),
            SizedBox(
              width: 240,
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  labelText: 'Search',
                  isDense: true,
                  prefixIcon: Icon(Icons.search, size: 18),
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: _edit,
              icon: const Icon(Icons.add),
              label: const Text('Add bill / extra charges'),
            ),
            Text('${rows.length} rows · Total ${rupees(total)}'),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _bills == null
              ? const Center(child: CircularProgressIndicator())
              : FeeTable(
                  key: ValueKey(_month),
                  columns: const [
                    'Bill Date',
                    'Admission No',
                    'Student Name',
                    'Month',
                    'Class',
                    'Monthly Fee',
                    'Admission Fee',
                    'Exam Fee',
                    'Transport',
                    'Copies',
                    'Others',
                    'Discount',
                    'Total',
                    'Remarks',
                    '',
                  ],
                  rowCount: rows.length,
                  emptyText: 'No bills for ${monthLabel(_month)}.',
                  row: (i) {
                    final b = rows[i];
                    final h = b.heads;
                    return DataRow(
                      cells: [
                        DataCell(Text(dayLabel(b.billDate))),
                        DataCell(Text(b.admissionNo)),
                        DataCell(Text(b.studentName)),
                        DataCell(Text(monthLabel(b.month))),
                        DataCell(Text(b.className)),
                        for (final value in [
                          h.monthly,
                          h.admission,
                          h.exam,
                          h.transport,
                          h.copies,
                          h.others,
                          h.discount,
                          h.total,
                        ])
                          DataCell(Text(rupees(value))),
                        DataCell(Text(b.remarks)),
                        DataCell(
                          Row(
                            children: [
                              IconButton(
                                tooltip: 'Edit',
                                icon: const Icon(Icons.edit, size: 18),
                                onPressed: () => _edit(b),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                ),
                                onPressed: () => _delete(b),
                              ),
                            ],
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

class _BillDialog extends StatefulWidget {
  final FeeRegisterRepository repository;
  final List<FeeStudent> students;
  final String month;
  final FeeBill? bill;

  const _BillDialog({
    required this.repository,
    required this.students,
    required this.month,
    this.bill,
  });

  @override
  State<_BillDialog> createState() => _BillDialogState();
}

class _BillDialogState extends State<_BillDialog> {
  static const _labels = [
    'Monthly Fee',
    'Admission Fee',
    'Exam Fee',
    'Transport',
    'Copies',
    'Others',
    'Discount',
  ];

  final _fields = List.generate(7, (_) => TextEditingController());
  final _remarks = TextEditingController();
  late String _month = widget.month;
  late String _billDate = widget.bill?.billDate ?? '${widget.month}-01';
  late FeeStudent? _student = widget.students
      .where((s) => s.id == widget.bill?.studentId)
      .firstOrNull;

  @override
  void initState() {
    super.initState();
    if (widget.bill != null) _fill(widget.bill);
  }

  @override
  void dispose() {
    for (final c in [..._fields, _remarks]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(FeeBill? bill) {
    final h = bill?.heads ?? const FeeHeads();
    final values = [
      h.monthly,
      h.admission,
      h.exam,
      h.transport,
      h.copies,
      h.others,
      h.discount,
    ];
    for (var i = 0; i < _fields.length; i++) {
      _fields[i].text = values[i] == 0 ? '' : '${values[i]}';
    }
    _remarks.text = bill?.remarks ?? '';
  }

  /// Loads the row already in Bills so that adding charges keeps it.
  Future<void> _loadExisting() async {
    final student = _student;
    if (student == null) return;
    final month = _month;
    final rows = await widget.repository.bills(
      month: month,
      studentId: student.id,
    );
    if (!mounted || month != _month || student.id != _student?.id) return;
    setState(() {
      _fill(rows.firstOrNull);
      _billDate = rows.firstOrNull?.billDate ?? '$month-01';
    });
  }

  Future<void> _save() async {
    final student = _student;
    if (student == null) {
      showMessage(context, 'Select a student from the list');
      return;
    }
    final v = _fields.map(amountOf).toList();
    try {
      await widget.repository.saveBill(
        studentId: student.id,
        month: _month,
        billDate: _billDate,
        heads: FeeHeads(
          monthly: v[0],
          admission: v[1],
          exam: v[2],
          transport: v[3],
          copies: v[4],
          others: v[5],
          discount: v[6],
        ),
        remarks: _remarks.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) showMessage(context, errorText(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.bill != null;
    return AlertDialog(
      title: Text(editing ? 'Edit bill row' : 'Add bill / extra charges'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (editing)
                Text(
                  '${widget.bill!.admissionNo} — ${widget.bill!.studentName} · '
                  '${monthLabel(_month)}',
                )
              else ...[
                StudentPicker(
                  students: widget.students,
                  onSelected: (s) {
                    _student = s;
                    _loadExisting();
                  },
                ),
                const SizedBox(height: 8),
                MonthField(
                  label: 'Month',
                  month: _month,
                  onChanged: (m) {
                    setState(() => _month = m);
                    _loadExisting();
                  },
                ),
              ],
              const SizedBox(height: 8),
              DateField(
                label: 'Bill Date',
                value: _billDate,
                onChanged: (d) => setState(() => _billDate = d),
              ),
              for (var i = 0; i < _labels.length; i++)
                AmountField(label: _labels[i], controller: _fields[i]),
              TextField(
                controller: _remarks,
                decoration: const InputDecoration(labelText: 'Remarks'),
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
