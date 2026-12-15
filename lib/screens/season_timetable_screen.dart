import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../database/database_helper.dart';
import '../models/season_timetable_model.dart';
import '../providers/providers.dart' hide NoticeProvider, TimetableProvider;
import '../repositories/season_timetable_repository.dart';
import '../services/pdf_output_service.dart';
import '../services/season_timetable_pdf_service.dart';
import '../themes/app_tokens.dart';

class SeasonTimetableScreen extends StatefulWidget {
  final String season;

  const SeasonTimetableScreen({super.key, required this.season});

  @override
  State<SeasonTimetableScreen> createState() => _SeasonTimetableScreenState();
}

class _SeasonTimetableScreenState extends State<SeasonTimetableScreen> {
  static const _royalBlue = Color(0xFF12388E);
  static const _orange = Color(0xFFFFE6D1);
  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];
  final _repository = SeasonTimetableRepository();
  final _tableVerticalController = ScrollController();
  final _tableHorizontalController = ScrollController();
  List<SeasonTimetablePeriod> _periods = [];
  List<SeasonTimetablePeriod> _savedPeriods = [];
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;
  String? _loadError;

  String get _seasonTitle => '${widget.season} Time Table';
  String get _fileStem => '${widget.season}_Time_Table';

  @override
  void dispose() {
    _tableVerticalController.dispose();
    _tableHorizontalController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final periods = await _repository.loadSeason(widget.season.toLowerCase());
      if (!mounted) return;
      setState(() {
        _periods = periods;
        _savedPeriods = _copyPeriods();
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Could not load the requested data. Please try again.';
      });
    }
  }

  List<SeasonTimetablePeriod> _copyPeriods() => _periods
      .map(
        (period) => SeasonTimetablePeriod(
          id: period.id,
          sortOrder: period.sortOrder,
          startTime: period.startTime,
          endTime: period.endTime,
          isBreak: period.isBreak,
          label: period.label,
          cells: Map<int, String>.from(period.cells),
        ),
      )
      .toList();

  Future<bool> _confirmDiscard() async {
    if (!_editing) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard unsaved changes?'),
        content: const Text('Your timetable edits have not been saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard == true;
  }

  Future<void> _onBack() async {
    if (await _confirmDiscard() && mounted) context.go('/timetable');
  }

  Future<void> _editCell(SeasonTimetablePeriod period, int day) async {
    final controller = TextEditingController(text: period.cells[day] ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          period.isBreak ? 'Break label' : '${_days[day - 1]} period text',
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          textInputAction: TextInputAction.done,
          onSubmitted: (text) => Navigator.pop(dialogContext, text),
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null) return;
    setState(() {
      if (period.isBreak) {
        period.label = value;
      } else {
        period.cells[day] = value;
      }
    });
  }

  Future<void> _editTimes(SeasonTimetablePeriod period) async {
    final start = TextEditingController(text: period.startTime);
    final end = TextEditingController(text: period.endTime);
    String? error;
    final result = await showDialog<(String, String)?>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Period Time'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter the time using 24-hour format, for example 08:00.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: start,
                autofocus: true,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(
                  labelText: 'Start time',
                  hintText: '08:00',
                ),
              ),
              TextField(
                controller: end,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(
                  labelText: 'End time',
                  hintText: '08:45',
                ),
                onSubmitted: (_) => _finishTimeDialog(
                  dialogContext,
                  setDialogState,
                  start,
                  end,
                  (value) => error = value,
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final invalid = _validateTimeRange(start.text, end.text);
                if (invalid != null) {
                  setDialogState(() => error = invalid);
                  return;
                }
                Navigator.pop(dialogContext, (
                  start.text.trim(),
                  end.text.trim(),
                ));
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    start.dispose();
    end.dispose();
    if (result == null) return;
    setState(() {
      period.startTime = result.$1;
      period.endTime = result.$2;
    });
  }

  void _finishTimeDialog(
    BuildContext dialogContext,
    StateSetter setDialogState,
    TextEditingController start,
    TextEditingController end,
    void Function(String?) setError,
  ) {
    final invalid = _validateTimeRange(start.text, end.text);
    if (invalid != null) {
      setDialogState(() => setError(invalid));
      return;
    }
    Navigator.pop(dialogContext, (start.text.trim(), end.text.trim()));
  }

  String? _validateTimeRange(String start, String end) {
    final startMinutes = _minutes(start);
    final endMinutes = _minutes(end);
    if (startMinutes == null || endMinutes == null)
      return 'Use 24-hour time in HH:mm format.';
    if (startMinutes >= endMinutes)
      return 'Start time must be before end time.';
    return null;
  }

  int? _minutes(String value) {
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(value.trim());
    if (match == null) return null;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return null;
    return hour * 60 + minute;
  }

  String _displayTime(String time) {
    final parts = time.split(':');
    if (parts.length != 2) return time;
    final hour = int.tryParse(parts[0]);
    if (hour == null) return time;
    return '${(hour % 12 == 0 ? 12 : hour % 12).toString().padLeft(2, '0')}:${parts[1]}';
  }

  bool get _hasOverlap {
    for (var i = 0; i < _periods.length; i++) {
      final aStart = _minutes(_periods[i].startTime);
      final aEnd = _minutes(_periods[i].endTime);
      if (aStart == null || aEnd == null || aStart >= aEnd) continue;
      for (var j = i + 1; j < _periods.length; j++) {
        final bStart = _minutes(_periods[j].startTime);
        final bEnd = _minutes(_periods[j].endTime);
        if (bStart != null && bEnd != null && aStart < bEnd && bStart < aEnd)
          return true;
      }
    }
    return false;
  }

  void _addPeriod(int index) {
    final period = SeasonTimetablePeriod(
      sortOrder: index + 1,
      startTime: '13:00',
      endTime: '13:45',
    );
    setState(() => _periods.insert(index + 1, period));
  }

  Future<void> _deletePeriod(int index) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete period?'),
        content: const Text('This removes the period and its timetable cells.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) setState(() => _periods.removeAt(index));
  }

  void _toggleBreak(SeasonTimetablePeriod period) {
    setState(() {
      period.isBreak = !period.isBreak;
      if (period.isBreak && period.label.isEmpty) period.label = 'Break';
      if (!period.isBreak && period.label == 'Break') period.label = '';
    });
  }

  Future<void> _save() async {
    for (final period in _periods) {
      final invalid = _validateTimeRange(period.startTime, period.endTime);
      if (invalid != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(invalid)));
        return;
      }
    }
    if (_hasOverlap) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Warning: Period times overlap. Saving is allowed.'),
        ),
      );
    }
    setState(() => _saving = true);
    try {
      await _repository.saveSeason(widget.season.toLowerCase(), _periods);
      if (!mounted) return;
      setState(() {
        _editing = false;
        _saving = false;
      });
      await _load();
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Time table saved.')));
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save timetable. Please try again.'),
        ),
      );
    }
  }

  Future<Uint8List> _pdfBytes(List<SeasonTimetablePeriod> periods) {
    final settings = context.read<SchoolSettingsProvider>();
    return SeasonTimetablePdfService.build(
      season: widget.season,
      periods: periods,
      schoolName: settings.documentSchoolName,
      schoolAddress: settings.settings?.schoolAddress ?? '',
      schoolPhone: settings.schoolPhone,
      logoBytes: settings.schoolLogoBytes,
    );
  }

  Future<void> _print() async {
    try {
      await PdfOutputService.preview(
        await _pdfBytes(_copyPeriods()),
        '$_fileStem.pdf',
        format: PdfPageFormat.a4.landscape,
      );
    } catch (error) {
      _showError('The operation failed. Please try again.');
    }
  }

  Future<void> _downloadPdf() async {
    try {
      final result = await PdfOutputService.download(
        await _pdfBytes(_copyPeriods()),
        '$_fileStem.pdf',
      );
      if (!mounted) return;
      if (result == null) return;
      PdfOutputService.showSavedSnackBar(context, result);
    } catch (error) {
      _showError('The operation failed. Please try again.');
    }
  }

  Future<void> _saveImage() async {
    try {
      final bytes = await _pdfBytes(_copyPeriods());
      final raster = await Printing.raster(bytes, dpi: 300).first;
      final png = await raster.toPng();
      final directory = Directory(await DatabaseHelper().getExportDirectory());
      if (!await directory.exists()) await directory.create(recursive: true);
      final desired =
          '${directory.path}${Platform.pathSeparator}$_fileStem.png';
      final path = _uniquePath(desired);
      await File(path).writeAsBytes(png, flush: true);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Saved image: $path')));
    } catch (error) {
      _showError('The operation failed. Please try again.');
    }
  }

  String _uniquePath(String desired) {
    if (!File(desired).existsSync()) return desired;
    final file = File(desired);
    var index = 1;
    var candidate =
        '${file.parent.path}${Platform.pathSeparator}${_fileStem}_$index.png';
    while (File(candidate).existsSync()) {
      index++;
      candidate =
          '${file.parent.path}${Platform.pathSeparator}${_fileStem}_$index.png';
    }
    return candidate;
  }

  void _showError(String message) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _confirmDiscard,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Row(
            children: [
              const Expanded(child: Divider(color: AppTokens.border)),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space12,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _seasonTitle.toUpperCase(),
                      style: const TextStyle(
                        color: _royalBlue,
                        fontSize: AppTokens.font18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: AppTokens.titleLetterSpacing,
                      ),
                    ),
                    const SizedBox(height: AppTokens.space4),
                    Container(
                      width: AppTokens.space32,
                      height: AppTokens.space4,
                      decoration: BoxDecoration(
                        color: AppTokens.orange,
                        borderRadius: BorderRadius.circular(AppTokens.radius10),
                      ),
                    ),
                  ],
                ),
              ),
              const Expanded(child: Divider(color: AppTokens.border)),
            ],
          ),
          leading: IconButton(
            onPressed: _onBack,
            icon: const Icon(Icons.arrow_back),
          ),
          actions: [
            if (!_editing)
              TextButton.icon(
                onPressed: _loading
                    ? null
                    : () => setState(() => _editing = true),
                icon: const Icon(Icons.edit),
                label: const Text('Edit timetable'),
              ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_loadError!),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_editing)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF1FF),
                          border: Border.all(color: const Color(0xFF0A54BF)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'To edit: tap a day cell and type the subject. Tap a time to change it. Use “Period options” to add, break, or delete a row. Then choose “Save changes”.',
                        ),
                      ),
                    if (_editing) _editToolbar(),
                    if (_hasOverlap)
                      Container(
                        padding: const EdgeInsets.all(8),
                        margin: const EdgeInsets.only(bottom: 8),
                        color: _orange,
                        child: const Text(
                          'Warning: Some period times overlap. You may still save the timetable.',
                        ),
                      ),
                    Expanded(child: _buildTable()),
                    const SizedBox(height: 8),
                    _actionButtons(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _editToolbar() => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final buttons = [
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save),
              label: Text(_saving ? 'Saving…' : 'Save changes'),
            ),
          ),
          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: _saving
                  ? null
                  : () => setState(() {
                      _periods = _savedPeriods
                          .map(
                            (period) => SeasonTimetablePeriod(
                              id: period.id,
                              sortOrder: period.sortOrder,
                              startTime: period.startTime,
                              endTime: period.endTime,
                              isBreak: period.isBreak,
                              label: period.label,
                              cells: Map<int, String>.from(period.cells),
                            ),
                          )
                          .toList();
                      _editing = false;
                    }),
              child: const Text('Cancel editing'),
            ),
          ),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _saving || _periods.isEmpty
                  ? null
                  : () => _addPeriod(_periods.length - 1),
              icon: const Icon(Icons.add),
              label: const Text('Add period at end'),
            ),
          ),
        ];
        if (constraints.maxWidth >= 900) {
          return Row(
            children: [
              for (var i = 0; i < buttons.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: buttons[i]),
              ],
            ],
          );
        }
        return Wrap(spacing: 8, runSpacing: 8, children: buttons);
      },
    ),
  );

  Widget _buildTable() => LayoutBuilder(
    builder: (context, constraints) {
      const minTableWidth = AppTokens.timetableMinWidth;
      const maxTableWidth = AppTokens.timetableMaxWidth;
      const timeColumnWidth = AppTokens.timetableTimeColumnWidth;
      final tableWidth = constraints.maxWidth
          .clamp(minTableWidth, maxTableWidth)
          .toDouble();
      final scrollContentWidth = constraints.maxWidth > maxTableWidth
          ? constraints.maxWidth
          : tableWidth;
      final dayColumnWidth = (tableWidth - timeColumnWidth) / _days.length;
      return Scrollbar(
        controller: _tableVerticalController,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _tableVerticalController,
          primary: false,
          child: Scrollbar(
            controller: _tableHorizontalController,
            thumbVisibility: true,
            scrollbarOrientation: ScrollbarOrientation.top,
            notificationPredicate: (notification) =>
                notification.metrics.axis == Axis.horizontal,
            child: SingleChildScrollView(
              controller: _tableHorizontalController,
              primary: false,
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: scrollContentWidth,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: tableWidth,
                    child: Column(
                      children: [
                        _headerRow(timeColumnWidth, dayColumnWidth),
                        for (var index = 0; index < _periods.length; index++)
                          _periodRow(
                            _periods[index],
                            index,
                            timeColumnWidth,
                            dayColumnWidth,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _headerRow(double timeWidth, double dayWidth) => Row(
    children: [
      _tableCell('Time', width: timeWidth, header: true),
      for (final day in _days) _tableCell(day, width: dayWidth, header: true),
    ],
  );

  Widget _periodRow(
    SeasonTimetablePeriod period,
    int index,
    double timeWidth,
    double dayWidth,
  ) {
    final background = period.isBreak
        ? _orange
        : index.isEven
        ? AppTokens.white
        : AppTokens.background;
    final timeContent = InkWell(
      onTap: _editing ? () => _editTimes(period) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${_displayTime(period.startTime)} - ${_displayTime(period.endTime)}',
              textAlign: TextAlign.center,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTokens.royalBlue,
                fontSize: AppTokens.font12,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (_editing) ...[
              const Text(
                'Tap time to edit',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppTokens.font12,
                  color: AppTokens.mutedText,
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Period options',
                onSelected: (value) {
                  if (value == 'add') _addPeriod(index);
                  if (value == 'break') _toggleBreak(period);
                  if (value == 'delete') _deletePeriod(index);
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'add',
                    child: Text('Add period below'),
                  ),
                  PopupMenuItem(
                    value: 'break',
                    child: Text(
                      period.isBreak
                          ? 'Make a normal period'
                          : 'Make this a break',
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete this period'),
                  ),
                ],
                child: const SizedBox(
                  width: AppTokens.compactIconButtonSize,
                  height: AppTokens.compactIconButtonSize,
                  child: Icon(Icons.more_horiz, size: 20),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    return Row(
      children: [
        _tableCellWidget(timeContent, width: timeWidth, background: background),
        if (period.isBreak)
          SizedBox(
            width: dayWidth * _days.length,
            child: InkWell(
              onTap: _editing ? () => _editCell(period, 1) : null,
              child: Container(
                height: AppTokens.timetableBreakHeight,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppTokens.breakStripeGradient,
                  border: Border.all(
                    color: AppTokens.border,
                    width: AppTokens.tableBorderWidth,
                  ),
                ),
                child: Text(
                  period.label.trim().isEmpty
                      ? 'B  R  E  A  K'
                      : 'B  R  E  A  K  ·  ${period.label}',
                  style: const TextStyle(
                    color: AppTokens.orange,
                    fontSize: AppTokens.font12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: AppTokens.badgeLetterSpacing,
                  ),
                ),
              ),
            ),
          )
        else
          for (var day = 1; day <= 6; day++)
            _tableCellWidget(
              InkWell(
                onTap: _editing ? () => _editCell(period, day) : null,
                child: Container(
                  height: AppTokens.timetableRowHeight,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(6),
                  child: _buildCellContent(
                    period.cells[day] ?? '',
                    isEditingEmpty:
                        _editing && (period.cells[day] ?? '').isEmpty,
                  ),
                ),
              ),
              width: dayWidth,
              background: background,
            ),
      ],
    );
  }

  Widget _buildCellContent(String value, {required bool isEditingEmpty}) {
    if (isEditingEmpty) {
      return const Text(
        'Tap to add subject',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppTokens.mutedText,
          fontSize: AppTokens.font12,
        ),
      );
    }

    final classMatch = RegExp(
      r'\bclass\s*(9|10)\b',
      caseSensitive: false,
    ).firstMatch(value);
    final subject = value
        .replaceAll(RegExp(r'\bclass\s*(9|10)\b', caseSensitive: false), '')
        .trim();
    final classNumber = classMatch?.group(1);

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (subject.isNotEmpty)
          Text(
            subject,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTokens.text,
              fontSize: AppTokens.font13,
              fontWeight: FontWeight.w600,
            ),
          ),
        if (classNumber != null) ...[
          if (subject.isNotEmpty) const SizedBox(height: AppTokens.space4),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space8,
              vertical: AppTokens.space4,
            ),
            decoration: BoxDecoration(
              color: classNumber == '9'
                  ? AppTokens.corporateBlue
                  : AppTokens.orange,
              borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            ),
            child: Text(
              'CLASS $classNumber',
              style: const TextStyle(
                color: AppTokens.white,
                fontSize: AppTokens.font12,
                fontWeight: FontWeight.w800,
                letterSpacing: AppTokens.badgeLetterSpacing,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _tableCell(
    String text, {
    required double width,
    bool header = false,
  }) => _tableCellWidget(
    Container(
      height: AppTokens.timetableHeaderHeight,
      alignment: Alignment.center,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: AppTokens.white,
          fontSize: AppTokens.font13,
          letterSpacing: AppTokens.badgeLetterSpacing,
        ),
      ),
    ),
    width: width,
    background: header ? _royalBlue : AppTokens.white,
  );

  Widget _tableCellWidget(
    Widget child, {
    required double width,
    required Color background,
  }) => Container(
    width: width,
    decoration: BoxDecoration(
      color: background,
      border: Border.all(
        color: AppTokens.border,
        width: AppTokens.tableBorderWidth,
      ),
    ),
    child: child,
  );

  Widget _actionButtons() => LayoutBuilder(
    builder: (context, constraints) {
      final buttons = [
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: _print,
            icon: const Icon(Icons.print),
            label: const Text('Print'),
          ),
        ),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: _downloadPdf,
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Download PDF'),
          ),
        ),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: _saveImage,
            icon: const Icon(Icons.image_outlined),
            label: const Text('Save as Image'),
          ),
        ),
      ];
      if (constraints.maxWidth >= 900) {
        return Row(
          children: [
            for (var i = 0; i < buttons.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: buttons[i]),
            ],
          ],
        );
      }
      return Wrap(spacing: 8, runSpacing: 8, children: buttons);
    },
  );
}
