import 'package:flutter/material.dart';

import '../../../repositories/fee_register_repository.dart';
import '../../../services/fee_card_pdf_service.dart';
import '../../../services/fee_register_math.dart';
import '../../../services/pdf_output_service.dart';
import 'register_widgets.dart';

/// The Student Statement sheet.
class StatementTab extends StatefulWidget {
  const StatementTab({super.key});

  @override
  State<StatementTab> createState() => _StatementTabState();
}

class _StatementTabState extends State<StatementTab> {
  final _repository = FeeRegisterRepository();
  FeeRegisterSettings? _settings;
  List<FeeStudent> _students = const [];
  FeeStudent? _student;
  FeeAccount? _account;
  late int _year;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final settings = await _repository.settings();
    final students = await _repository.students();
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _students = students;
      _year = sessionYearOf(
        monthKey(DateTime.now()),
        settings.sessionStartMonth,
      );
    });
  }

  Future<void> _select(FeeStudent? student) async {
    setState(() {
      _student = student;
      _account = null;
    });
    if (student == null) return;
    final accounts = await _repository.accounts([student.id]);
    if (mounted && _student?.id == student.id) {
      setState(() => _account = accounts[student.id]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    if (settings == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final student = _student;
    final account = _account;
    final start = settings.sessionStartMonth;
    final months = account?.statement(_year, startMonth: start);
    final opening = account?.balanceBefore(sessionMonths(_year, start).first);
    final lifetime = account?.lifetime(
      firstYear: settings.firstSessionYear,
      today: DateTime.now(),
      startMonth: start,
    );
    final years = {
      _year,
      ...?lifetime?.map((s) => s.year),
      for (var y = settings.firstSessionYear; y <= _year; y++) y,
    }.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 340,
              child: StudentPicker(students: _students, onSelected: _select),
            ),
            SizedBox(
              width: 160,
              child: DropdownButtonFormField<int>(
                isExpanded: true,
                initialValue: _year,
                decoration: const InputDecoration(
                  labelText: 'Session',
                  isDense: true,
                ),
                items: [
                  for (final y in years)
                    DropdownMenuItem(value: y, child: Text(sessionLabel(y))),
                ],
                onChanged: (y) => setState(() => _year = y ?? _year),
              ),
            ),
            FilledButton.icon(
              onPressed: student == null || account == null
                  ? null
                  : () async => PdfOutputService.preview(
                      await FeeCardPdfService.statement(
                        settings: settings,
                        student: student,
                        year: _year,
                        openingBeforeSession: opening!,
                        months: months!,
                        lifetime: lifetime!,
                      ),
                      'fee_statement_${student.admissionNo}.pdf',
                      format: FeeCardPdfService.statementFormat,
                    ),
              icon: const Icon(Icons.print),
              label: const Text('Print statement'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: student == null || account == null
              ? const Center(child: Text('Select a student.'))
              : ListView(
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Wrap(
                          spacing: 24,
                          runSpacing: 6,
                          children: [
                            Text('Student: ${student.name}'),
                            Text('Father: ${student.fatherName}'),
                            Text('Class: ${student.classLabel}'),
                            Text(
                              'Status: ${student.active ? 'Active' : 'Left'}',
                            ),
                            Text(
                              'Admission Date: ${dayLabel(student.admissionDate)}',
                            ),
                            Text(
                              'Opening Balance: ${rupees(student.openingBalance)}',
                            ),
                            Text(
                              'BALANCE TODAY: ${rupees(account.balance)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _table(
                      'MONTH-WISE RECORD - SESSION ${sessionLabel(_year)}',
                      FeeCardPdfService.statementColumns,
                      months!.map(FeeCardPdfService.statementCells).toList(),
                    ),
                    Text('Opening (before session): ${rupees(opening!)}'),
                    _table(
                      'LIFETIME SUMMARY (every session since admission)',
                      const [
                        'Session',
                        'Class',
                        'Total Charged',
                        'Total Paid',
                        'Closing Balance',
                      ],
                      [
                        for (final s in lifetime!)
                          [
                            sessionLabel(s.year),
                            s.className ?? '',
                            rupees(s.charged),
                            rupees(s.paid),
                            rupees(s.closingBalance),
                          ],
                      ],
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _table(String title, List<String> columns, List<List<String>> rows) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(title, style: Theme.of(context).textTheme.titleSmall),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 20,
              headingRowHeight: 38,
              dataRowMinHeight: 30,
              dataRowMaxHeight: 34,
              columns: [for (final c in columns) DataColumn(label: Text(c))],
              rows: [
                for (final row in rows)
                  DataRow(cells: [for (final v in row) DataCell(Text(v))]),
              ],
            ),
          ),
        ],
      );
}
