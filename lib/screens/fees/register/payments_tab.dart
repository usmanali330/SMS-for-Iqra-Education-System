import 'package:flutter/material.dart';

import '../../../repositories/fee_register_repository.dart';
import '../../../services/fee_register_math.dart';
import 'register_widgets.dart';

/// The Payments sheet with a new-row form above it.
class PaymentsTab extends StatefulWidget {
  const PaymentsTab({super.key});

  @override
  State<PaymentsTab> createState() => _PaymentsTabState();
}

class _PaymentsTabState extends State<PaymentsTab> {
  final _repository = FeeRegisterRepository();
  final _receipt = TextEditingController();
  final _amount = TextEditingController();
  final _remarks = TextEditingController();
  String _date = DateTime.now().toIso8601String().split('T').first;
  String _forMonth = monthKey(DateTime.now());
  List<FeeStudent> _students = const [];
  List<FeePayment>? _payments;
  FeeStudent? _student;
  int _formVersion = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _receipt.dispose();
    _amount.dispose();
    _remarks.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final students = await _repository.students();
    final payments = await _repository.payments();
    final next = await _repository.nextReceiptNo();
    if (!mounted) return;
    setState(() {
      _students = students;
      _payments = payments;
      _student = students.where((s) => s.id == _student?.id).firstOrNull;
      if (_receipt.text.isEmpty) _receipt.text = next;
    });
  }

  Future<void> _save() async {
    final student = _student;
    if (student == null) {
      showMessage(context, 'Select a student from the list');
      return;
    }
    setState(() => _busy = true);
    try {
      await _repository.addPayment(
        studentId: student.id,
        paymentDate: _date,
        receiptNo: _receipt.text,
        forMonth: _forMonth,
        amount: amountOf(_amount),
        remarks: _remarks.text,
      );
      final saved = 'Receipt ${_receipt.text.trim()} saved';
      _receipt.clear();
      _amount.clear();
      _remarks.clear();
      _student = null;
      _formVersion++;
      await _load();
      if (!mounted) return;
      showMessage(context, saved);
      await refreshFeeFigures(context);
    } catch (error) {
      if (mounted) showMessage(context, errorText(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _void(FeePayment payment) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Void receipt ${payment.receiptNo}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Reason (required)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(ctx, controller.text);
              }
            },
            child: const Text('Void payment'),
          ),
        ],
      ),
    );
    if (reason == null || !mounted) return;
    try {
      await _repository.voidPayment(payment.id, reason);
      await _load();
      if (mounted) await refreshFeeFigures(context);
    } catch (error) {
      if (mounted) showMessage(context, errorText(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final payments = _payments;
    if (payments == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 320,
              child: StudentPicker(
                key: ValueKey(_formVersion),
                students: _students,
                onSelected: (s) => setState(() => _student = s),
              ),
            ),
            DateField(
              label: 'Payment Date',
              value: _date,
              onChanged: (v) => setState(() => _date = v),
            ),
            SizedBox(
              width: 130,
              child: TextField(
                controller: _receipt,
                decoration: const InputDecoration(
                  labelText: 'Receipt No',
                  isDense: true,
                ),
              ),
            ),
            MonthField(
              label: 'For Month (fee card)',
              month: _forMonth,
              onChanged: (m) => setState(() => _forMonth = m),
            ),
            SizedBox(
              width: 130,
              child: AmountField(label: 'Amount Paid', controller: _amount),
            ),
            SizedBox(
              width: 200,
              child: TextField(
                controller: _remarks,
                decoration: const InputDecoration(
                  labelText: 'Remarks',
                  isDense: true,
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.save),
              label: const Text('Save payment'),
            ),
            if (_student != null)
              Text(
                'Current balance: ${rupees(_student!.balance)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: FeeTable(
            columns: const [
              'Payment Date',
              'Receipt No',
              'Admission No',
              'Student Name',
              'For Month',
              'Amount Paid',
              'Remarks',
              '',
            ],
            rowCount: payments.length,
            emptyText: 'No payments yet.',
            row: (i) {
              final p = payments[i];
              final style = p.voided
                  ? const TextStyle(decoration: TextDecoration.lineThrough)
                  : null;
              DataCell cell(String text) => DataCell(Text(text, style: style));
              return DataRow(
                cells: [
                  cell(dayLabel(p.paymentDate)),
                  cell(p.receiptNo),
                  cell(p.admissionNo),
                  cell(p.studentName),
                  cell(monthLabel(p.forMonth)),
                  cell(rupees(p.amount)),
                  DataCell(
                    Text(p.voided ? 'Voided: ${p.voidReason}' : p.remarks),
                  ),
                  DataCell(
                    p.voided
                        ? const SizedBox.shrink()
                        : TextButton(
                            onPressed: () => _void(p),
                            child: const Text('Void'),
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
