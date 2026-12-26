import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../providers/fee_provider.dart';
import '../../../providers/student_provider.dart';
import '../../../repositories/fee_register_repository.dart';
import '../../../services/fee_register_math.dart';

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

String errorText(Object error) =>
    error is ArgumentError ? '${error.message}' : error.toString();

/// Updates dashboard revenue and student fee badges after money changes.
Future<void> refreshFeeFigures(BuildContext context) async {
  final fees = context.read<SchoolFeeProvider?>();
  final students = context.read<StudentProvider?>();
  await fees?.fetchSummary();
  await students?.refreshFeeStatuses();
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// Month stepper showing the sheet's `Nov-2026` form.
class MonthField extends StatelessWidget {
  final String label;
  final String month;
  final ValueChanged<String> onChanged;

  const MonthField({
    super.key,
    required this.label,
    required this.month,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final date = monthStart(month);
    void shift(int by) =>
        onChanged(monthKey(DateTime(date.year, date.month + by)));
    return SizedBox(
      width: 200,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, isDense: true),
        child: Row(
          children: [
            InkWell(
              onTap: () => shift(-1),
              child: const Icon(Icons.chevron_left, size: 20),
            ),
            Expanded(
              child: Text(monthLabel(month), textAlign: TextAlign.center),
            ),
            InkWell(
              onTap: () => shift(1),
              child: const Icon(Icons.chevron_right, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

/// Date shown as `01-Nov-2026`; value is an ISO date.
class DateField extends StatelessWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 200,
    child: InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.tryParse(value) ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          onChanged(picked.toIso8601String().split('T').first);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          suffixIcon: const Icon(Icons.calendar_today, size: 16),
        ),
        child: Text(dayLabel(value)),
      ),
    ),
  );
}

class AmountField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool allowNegative;

  const AmountField({
    super.key,
    required this.label,
    required this.controller,
    this.allowNegative = false,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.allow(
        RegExp(allowNegative ? r'^-?\d*' : r'\d'),
      ),
    ],
    decoration: InputDecoration(labelText: label, isDense: true),
  );
}

int amountOf(TextEditingController controller) =>
    int.tryParse(controller.text.trim()) ?? 0;

/// Picks a student by admission number or name.
class StudentPicker extends StatelessWidget {
  final List<FeeStudent> students;
  final FeeStudent? initial;
  final ValueChanged<FeeStudent?> onSelected;

  const StudentPicker({
    super.key,
    required this.students,
    required this.onSelected,
    this.initial,
  });

  static String _label(FeeStudent s) =>
      '${s.admissionNo} — ${s.name} (${s.classLabel})';

  @override
  Widget build(BuildContext context) => Autocomplete<FeeStudent>(
    initialValue: TextEditingValue(
      text: initial == null ? '' : _label(initial!),
    ),
    displayStringForOption: _label,
    optionsBuilder: (value) =>
        students.where((s) => s.matches(value.text)).take(30),
    onSelected: onSelected,
    fieldViewBuilder: (context, controller, focus, submit) => TextField(
      controller: controller,
      focusNode: focus,
      onChanged: (_) => onSelected(null),
      onSubmitted: (_) => submit(),
      decoration: const InputDecoration(
        labelText: 'Admission No or student name',
        isDense: true,
        prefixIcon: Icon(Icons.search, size: 18),
      ),
    ),
  );
}

/// Sheet-like table, 50 rows to a page.
class FeeTable extends StatefulWidget {
  final List<String> columns;
  final int rowCount;
  final DataRow Function(int index) row;
  final String emptyText;

  const FeeTable({
    super.key,
    required this.columns,
    required this.rowCount,
    required this.row,
    this.emptyText = 'No records.',
  });

  @override
  State<FeeTable> createState() => _FeeTableState();
}

class _FeeTableState extends State<FeeTable> {
  static const _pageSize = 50;
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.rowCount == 0) return Center(child: Text(widget.emptyText));
    final pages = (widget.rowCount / _pageSize).ceil();
    final page = _page.clamp(0, pages - 1);
    final start = page * _pageSize;
    final end = (start + _pageSize).clamp(0, widget.rowCount);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 20,
                headingRowHeight: 40,
                dataRowMinHeight: 34,
                dataRowMaxHeight: 40,
                columns: [
                  for (final name in widget.columns)
                    DataColumn(
                      label: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
                rows: [for (var i = start; i < end; i++) widget.row(i)],
              ),
            ),
          ),
        ),
        if (pages > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('${start + 1}–$end of ${widget.rowCount}'),
              IconButton(
                onPressed: page == 0
                    ? null
                    : () => setState(() => _page = page - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                onPressed: page == pages - 1
                    ? null
                    : () => setState(() => _page = page + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
      ],
    );
  }
}
