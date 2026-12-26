import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../repositories/class_repository.dart';
import '../../../repositories/fee_register_repository.dart';
import 'register_widgets.dart';

/// The Settings sheet. Classes come from Class Management.
class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  final _repository = FeeRegisterRepository();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _mobile = TextEditingController();
  final _note = TextEditingController();
  final _year = TextEditingController();
  int _startMonth = 4;
  List<String> _classes = const [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_name, _address, _mobile, _note, _year]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final s = await _repository.settings();
    final classes = await ClassRepository().getAllClasses();
    if (!mounted) return;
    setState(() {
      _name.text = s.schoolName;
      _address.text = s.address;
      _mobile.text = s.mobile;
      _note.text = s.dueNote;
      _year.text = '${s.firstSessionYear}';
      _startMonth = s.sessionStartMonth;
      _classes = {for (final c in classes) c.className}.toList();
      _loaded = true;
    });
  }

  Future<void> _save() async {
    try {
      await _repository.saveSettings(
        FeeRegisterSettings(
          schoolName: _name.text,
          address: _address.text,
          mobile: _mobile.text,
          dueNote: _note.text,
          sessionStartMonth: _startMonth,
          firstSessionYear:
              int.tryParse(_year.text.trim()) ?? DateTime.now().year,
        ),
      );
      if (mounted) showMessage(context, 'Fee settings saved');
    } catch (error) {
      if (mounted) showMessage(context, errorText(error));
    }
  }

  Widget _field(String label, TextEditingController controller) => TextField(
    controller: controller,
    decoration: InputDecoration(labelText: label, isDense: true),
  );

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const Center(child: CircularProgressIndicator());
    return ListView(
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _field('School Name', _name),
                _field('Address', _address),
                _field('Mobile', _mobile),
                _field('Due Date note', _note),
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: _startMonth,
                  decoration: const InputDecoration(
                    labelText: 'Session starts in month',
                    isDense: true,
                  ),
                  items: [
                    for (var i = 0; i < 12; i++)
                      DropdownMenuItem(value: i + 1, child: Text(_months[i])),
                  ],
                  onChanged: (v) => _startMonth = v ?? _startMonth,
                ),
                _field('First session year (for Statement)', _year),
                const SizedBox(height: 12),
                FilledButton(onPressed: _save, child: const Text('Save')),
                const SizedBox(height: 20),
                Text('Classes', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final name in _classes) Chip(label: Text(name)),
                  ],
                ),
                TextButton(
                  onPressed: () => context.push('/classes'),
                  child: const Text('Manage classes'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
