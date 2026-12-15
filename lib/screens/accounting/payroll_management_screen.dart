import 'package:flutter/material.dart';
import '../../models/payroll_model.dart';
import '../../repositories/payroll_repository.dart';
import '../../repositories/teacher_repository.dart';
import '../../services/payroll_service.dart';
import '../../services/payroll_pdf_service.dart';
import '../../services/pdf_output_service.dart';
import '../../services/settings_service.dart';
import '../../themes/app_tokens.dart';

class PayrollManagementScreen extends StatefulWidget {
  const PayrollManagementScreen({super.key});
  @override
  State<PayrollManagementScreen> createState() =>
      _PayrollManagementScreenState();
}

class _PayrollManagementScreenState extends State<PayrollManagementScreen> {
  final _service = PayrollService();
  final _repo = PayrollRepository();
  final _teachers = TeacherRepository();
  late String _month;
  List<PayrollRecord> _rows = [];
  bool _loading = true;
  String? _error;
  String _money(int n) => SettingsService().formatCurrency(n / 100);
  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _rows = await _service.list(month: _month);
      _error = null;
    } catch (_) {
      _error = 'Could not load payroll. Check the staff records and retry.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _generate() async {
    try {
      final n = await _service.generate(_month);
      await _load();
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Generated $n draft payroll record(s). Existing staff/month records were kept.',
            ),
          ),
        );
    } catch (_) {
      _message('Could not generate payroll. Check staff records and retry.');
    }
  }

  Future<void> _setupStaff() async {
    final teachers = await _teachers.getTeachersPage(status: 1, limit: 500);
    if (!mounted) return;
    if (teachers.isEmpty) {
      _message('No active staff records found.');
      return;
    }
    final selected = ValueNotifier<int?>(teachers.first.id);
    final basic = TextEditingController(),
        allow = TextEditingController(text: '0'),
        deduct = TextEditingController(text: '0');
    final initial = await _repo.setup(teachers.first.id!);
    basic.text = initial == null
        ? '${((teachers.first.salary ?? 0) * 100).round()}'
        : '${initial['basic_pay']}';
    if (initial != null) {
      allow.text = '${initial['allowances']}';
      deduct.text = '${initial['deductions']}';
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Salary setup per staff'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ValueListenableBuilder<int?>(
                valueListenable: selected,
                builder: (context, value, child) => DropdownButton<int>(
                  value: value,
                  items: teachers
                      .map(
                        (t) =>
                            DropdownMenuItem(value: t.id, child: Text(t.name)),
                      )
                      .toList(),
                  onChanged: (id) async {
                    selected.value = id;
                    if (id != null) {
                      final teacher = teachers.firstWhere((t) => t.id == id);
                      final row = await _repo.setup(id);
                      setD(() {
                        basic.text = row == null
                            ? '${((teacher.salary ?? 0) * 100).round()}'
                            : '${row['basic_pay']}';
                        allow.text = row == null ? '0' : '${row['allowances']}';
                        deduct.text = row == null
                            ? '0'
                            : '${row['deductions']}';
                      });
                    }
                  },
                ),
              ),
              TextField(
                controller: basic,
                decoration: const InputDecoration(
                  labelText: 'Basic pay (minor units)',
                ),
              ),
              TextField(
                controller: allow,
                decoration: const InputDecoration(
                  labelText: 'Allowances (minor units)',
                ),
              ),
              TextField(
                controller: deduct,
                decoration: const InputDecoration(
                  labelText: 'Deductions (minor units)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save setup'),
            ),
          ],
        ),
      ),
    );
    if (ok == true && selected.value != null) {
      try {
        await _service.saveSetup(
          staffId: selected.value!,
          basicPay: int.parse(basic.text),
          allowances: int.parse(allow.text),
          deductions: int.parse(deduct.text),
        );
        _message('Salary setup saved.');
      } catch (_) {
        _message(
          'Could not save salary setup. Please check the entered amounts.',
        );
      }
    }
  }

  void _message(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  Future<void> _edit(PayrollRecord p) async {
    final adjustments = await _repo.adjustments(p.id);
    if (!mounted) return;
    final basic = TextEditingController(
      text: (p.basicPay / 100).toStringAsFixed(2),
    );
    final allow = TextEditingController(
      text: (p.allowances / 100).toStringAsFixed(2),
    );
    final deduct = TextEditingController(
      text: (p.deductions / 100).toStringAsFixed(2),
    );
    final notes = TextEditingController(text: p.notes ?? '');
    final list = [...adjustments];
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text('Draft payroll · ${p.staffName}'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: basic,
                    decoration: const InputDecoration(labelText: 'Basic pay'),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: allow,
                    decoration: const InputDecoration(labelText: 'Allowances'),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: deduct,
                    decoration: const InputDecoration(labelText: 'Deductions'),
                    keyboardType: TextInputType.number,
                  ),
                  const Divider(),
                  ...list.asMap().entries.map(
                    (entry) => ListTile(
                      dense: true,
                      title: Text(
                        '${entry.value.type}: ${entry.value.description ?? ''}',
                      ),
                      subtitle: Text(_money(entry.value.amount)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => setD(() => list.removeAt(entry.key)),
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final item = await _addAdjustment(ctx);
                      if (item != null) setD(() => list.add(item));
                    },
                    icon: const Icon(Icons.add),
                    label: const Text(
                      'Add absence, advance, loan, bonus, or fine',
                    ),
                  ),
                  TextField(
                    controller: notes,
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save draft'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      try {
        await _service.updateDraft(
          payrollId: p.id,
          basicPay: ((double.tryParse(basic.text) ?? 0) * 100).round(),
          allowances: ((double.tryParse(allow.text) ?? 0) * 100).round(),
          deductions: ((double.tryParse(deduct.text) ?? 0) * 100).round(),
          notes: notes.text,
          adjustments: list,
        );
        await _load();
      } catch (_) {
        _message(
          'Could not save the draft. Please review the entered amounts.',
        );
      }
    }
  }

  Future<PayrollAdjustment?> _addAdjustment(BuildContext parent) async {
    final type = ValueNotifier<String>('Absence');
    final amount = TextEditingController();
    final description = TextEditingController();
    return showDialog<PayrollAdjustment>(
      context: parent,
      builder: (dialog) => AlertDialog(
        title: const Text('Add adjustment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<String>(
              valueListenable: type,
              builder: (context, value, child) => DropdownButton<String>(
                value: value,
                items: ['Absence', 'Advance', 'Loan', 'Bonus', 'Fine']
                    .map((x) => DropdownMenuItem(value: x, child: Text(x)))
                    .toList(),
                onChanged: (x) => type.value = x ?? value,
              ),
            ),
            TextField(
              controller: amount,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            TextField(
              controller: description,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => double.tryParse(amount.text) == null
                ? null
                : Navigator.pop(
                    dialog,
                    PayrollAdjustment(
                      type: type.value,
                      amount: ((double.tryParse(amount.text) ?? 0) * 100)
                          .round(),
                      description: description.text,
                    ),
                  ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _approve(PayrollRecord p) async {
    try {
      await _service.approve(p.id);
      await _load();
    } catch (_) {
      _message('Could not approve this payroll record. Please retry.');
    }
  }

  Future<void> _pay(PayrollRecord p) async {
    final amount = TextEditingController(
      text: (p.due / 100).toStringAsFixed(2),
    );
    String method = 'Cash';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text('Pay ${p.staffName} · ${p.month}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Remaining: ${_money(p.due)}'),
              TextField(
                controller: amount,
                decoration: const InputDecoration(labelText: 'Payment amount'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              DropdownButton<String>(
                value: method,
                items: ['Cash', 'Bank Transfer', 'Cheque', 'Other']
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) => setD(() => method = v ?? method),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Record payment'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      try {
        await _service.pay(
          payrollId: p.id,
          amount: ((double.tryParse(amount.text) ?? 0) * 100).round(),
          date: DateTime.now().toIso8601String().substring(0, 10),
          method: method,
        );
        await _load();
      } catch (_) {
        _message(
          'Could not record payment. Check the amount and cashbook account.',
        );
      }
    }
  }

  Future<void> _slip(PayrollRecord p) async {
    try {
      final bytes = await PayrollPdfService.salarySlip(p);
      await PdfOutputService.previewThenDownload(
        bytes,
        'Salary_Slip_${p.month}_${p.staffId}.pdf',
      );
    } catch (_) {
      _message('Could not print the salary slip. Please retry.');
    }
  }

  Future<void> _sheet() async {
    try {
      final rows = await _service.list(month: _month);
      final bytes = await PayrollPdfService.monthlySheet(_month, rows);
      await PdfOutputService.previewThenDownload(
        bytes,
        'Payroll_${_month}.pdf',
      );
    } catch (_) {
      _message('Could not print the payroll sheet. Please retry.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Salary & Payroll')),
      body: Padding(
        padding: EdgeInsets.all(
          MediaQuery.sizeOf(context).width < 600
              ? 12
              : AppTokens.desktopPagePadding,
        ),
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 140,
                  child: TextFormField(
                    initialValue: _month,
                    decoration: const InputDecoration(
                      labelText: 'Month (YYYY-MM)',
                    ),
                    onFieldSubmitted: (v) {
                      if (RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(v)) {
                        _month = v;
                        _load();
                      }
                    },
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _setupStaff,
                  icon: const Icon(Icons.tune),
                  label: const Text('Salary setup'),
                ),
                FilledButton.icon(
                  onPressed: _generate,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Generate monthly payroll'),
                ),
                OutlinedButton.icon(
                  onPressed: _sheet,
                  icon: const Icon(Icons.print),
                  label: const Text('Print payroll sheet'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? Center(child: Text(_error!))
                  : _rows.isEmpty
                  ? const Center(
                      child: Text(
                        'No payroll for this month. Generate drafts from active staff records.',
                      ),
                    )
                  : ListView.builder(
                      itemCount: _rows.length,
                      itemBuilder: (ctx, i) {
                        final p = _rows[i];
                        return Card(
                          child: ListTile(
                            title: Text('${p.staffName} · ${_money(p.netPay)}'),
                            subtitle: Text(
                              'Basic ${_money(p.basicPay)} · Allowances ${_money(p.allowances)} · Deductions ${_money(p.deductions)}\n${p.status} · Paid ${_money(p.paidAmount)} · Due ${_money(p.due)}',
                            ),
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              tooltip: 'Payroll actions',
                              onSelected: (action) {
                                switch (action) {
                                  case 'print':
                                    _slip(p);
                                    break;
                                  case 'edit':
                                    _edit(p);
                                    break;
                                  case 'approve':
                                    _approve(p);
                                    break;
                                  case 'pay':
                                    _pay(p);
                                    break;
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'print',
                                  child: Text('Print salary slip'),
                                ),
                                if (p.status == 'Draft') ...[
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit draft'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'approve',
                                    child: Text('Approve and lock'),
                                  ),
                                ],
                                if (p.status == 'Approved' ||
                                    p.status == 'Partially Paid')
                                  const PopupMenuItem(
                                    value: 'pay',
                                    child: Text('Record payment'),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
