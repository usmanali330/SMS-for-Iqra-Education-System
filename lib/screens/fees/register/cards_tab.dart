import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';

import '../../../providers/providers.dart' show SchoolSettingsProvider;
import '../../../repositories/fee_register_repository.dart';
import '../../../services/fee_card_pdf_service.dart';
import '../../../services/fee_register_math.dart';
import 'register_widgets.dart';

/// The Print Cards sheet: card month, then a class or one admission number.
class CardsTab extends StatefulWidget {
  const CardsTab({super.key});

  @override
  State<CardsTab> createState() => _CardsTabState();
}

class _CardsTabState extends State<CardsTab> {
  final _repository = FeeRegisterRepository();
  final _single = TextEditingController();
  String _month = monthKey(DateTime.now());
  String? _class;
  FeeRegisterSettings? _settings;
  List<FeeStudent> _students = const [];
  List<FeeCardData>? _cards;
  int _version = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _single.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final settings = await _repository.settings();
    final students = await _repository.students();
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _students = students;
      _cards = null;
    });
  }

  /// One Active student per page, or the single admission number.
  List<FeeStudent> get _selected {
    final single = _single.text.trim().toLowerCase();
    if (single.isNotEmpty) {
      return _students
          .where((s) => s.admissionNo.toLowerCase() == single)
          .toList();
    }
    if (_class == null) return const [];
    return _students.where((s) => s.active && s.className == _class).toList();
  }

  Future<void> _preview() async {
    final selected = _selected;
    final month = _month;
    final accounts = await _repository.accounts(selected.map((s) => s.id));
    final cards = [
      for (final student in selected)
        FeeCardData(
          student: student,
          figures: accounts[student.id]!.card(
            month,
            startMonth: _settings!.sessionStartMonth,
          ),
          billDate:
              accounts[student.id]!.bills
                  .where((b) => b.month == month)
                  .firstOrNull
                  ?.billDate ??
              '$month-01',
        ),
    ];
    if (!mounted) return;
    setState(() {
      _cards = cards;
      _version++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    if (settings == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final classes = {for (final s in _students) s.className}..remove('');
    final pages = _selected.length;
    final cards = _cards;
    final schoolLogo = context
        .watch<SchoolSettingsProvider?>()
        ?.schoolLogoBytes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MonthField(
              label: 'Card Month',
              month: _month,
              onChanged: (m) => setState(() {
                _month = m;
                _cards = null;
              }),
            ),
            SizedBox(
              width: 180,
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _class,
                decoration: const InputDecoration(
                  labelText: 'Class',
                  isDense: true,
                ),
                items: [
                  for (final name in classes)
                    DropdownMenuItem(value: name, child: Text(name)),
                ],
                onChanged: (v) => setState(() {
                  _class = v;
                  _cards = null;
                }),
              ),
            ),
            SizedBox(
              width: 220,
              child: TextField(
                controller: _single,
                onChanged: (_) => setState(() => _cards = null),
                decoration: const InputDecoration(
                  labelText: 'Single Admission No',
                  isDense: true,
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: pages == 0 ? null : _preview,
              icon: const Icon(Icons.preview),
              label: const Text('Show cards'),
            ),
            Text('Pages to print: $pages (A4, Parent + School copy)'),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: cards == null || cards.isEmpty
              ? const Center(
                  child: Text(
                    'Choose a class or admission number, then Show cards.',
                  ),
                )
              : PdfPreview(
                  key: ValueKey(_version),
                  initialPageFormat: PdfPageFormat.a4,
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  canDebug: false,
                  pdfFileName: 'fee_cards_$_month.pdf',
                  build: (_) async => FeeCardPdfService.cards(
                    cards: cards,
                    settings: settings,
                    logo: schoolLogo ?? await FeeCardPdfService.defaultLogo(),
                  ),
                ),
        ),
      ],
    );
  }
}
