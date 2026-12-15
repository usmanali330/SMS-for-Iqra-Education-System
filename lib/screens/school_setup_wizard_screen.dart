import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/providers.dart';
import '../themes/app_tokens.dart';

const _setupSteps = <({String title, String description, List<String> keys})>[
  (
    title: 'School identity',
    description: 'Enter the school name and basic identity.',
    keys: [
      'school_name',
      'short_name',
      'school_code',
      'school_type',
      'education_level',
      'established_year',
      'school_motto',
      'principal_name',
      'registration_no',
      'description',
    ],
  ),
  (
    title: 'Address and contact',
    description: 'Add the school’s location and contact details.',
    keys: [
      'school_address',
      'country',
      'province',
      'district',
      'city',
      'area',
      'postal_code',
      'school_phone',
      'alternative_phone',
      'whatsapp_number',
      'school_email',
      'school_website',
    ],
  ),
  (
    title: 'Academics and finance',
    description: 'Choose the current session and default currency.',
    keys: [
      'academic_session',
      'session_start_date',
      'session_end_date',
      'available_classes',
      'available_sections',
      'working_days',
      'currency_code',
      'currency_symbol',
      'financial_year',
      'time_zone',
      'date_format',
    ],
  ),
  (
    title: 'Review and finish',
    description: 'Check the information and complete setup.',
    keys: [],
  ),
];

const _fieldLabels = <String, String>{
  'school_name': 'School Name',
  'short_name': 'Short School Name',
  'school_code': 'School Code',
  'school_type': 'School Type',
  'education_level': 'Education Level',
  'established_year': 'Established Year',
  'school_motto': 'School Motto',
  'principal_name': 'Principal Name',
  'registration_no': 'Registration Number',
  'description': 'Description',
  'school_address': 'Complete Address',
  'country': 'Country',
  'province': 'Province / State',
  'district': 'District',
  'city': 'City',
  'area': 'Area',
  'postal_code': 'Postal Code',
  'school_phone': 'School Phone',
  'alternative_phone': 'Alternative Phone',
  'whatsapp_number': 'WhatsApp Number',
  'school_email': 'School Email',
  'school_website': 'School Website',
  'academic_session': 'Academic Session',
  'session_start_date': 'Session Start Date',
  'session_end_date': 'Session End Date',
  'available_classes': 'Available Classes',
  'available_sections': 'Available Sections',
  'working_days': 'Working Days',
  'currency_code': 'Currency Code',
  'currency_symbol': 'Currency Symbol',
  'financial_year': 'Financial Year',
  'time_zone': 'Time Zone',
  'date_format': 'Date Format',
};

const _configurationKeys = <String>{
  'short_name',
  'school_code',
  'school_type',
  'education_level',
  'established_year',
  'school_motto',
  'description',
  'country',
  'province',
  'district',
  'city',
  'area',
  'postal_code',
  'alternative_phone',
  'whatsapp_number',
  'session_start_date',
  'session_end_date',
  'available_classes',
  'available_sections',
  'working_days',
  'currency_code',
  'currency_symbol',
  'financial_year',
  'time_zone',
  'date_format',
};

class SchoolSetupWizardScreen extends StatefulWidget {
  const SchoolSetupWizardScreen({super.key});

  @override
  State<SchoolSetupWizardScreen> createState() =>
      _SchoolSetupWizardScreenState();
}

class _SchoolSetupWizardScreenState extends State<SchoolSetupWizardScreen> {
  final _forms = List.generate(3, (_) => GlobalKey<FormState>());
  final Map<String, TextEditingController> _controllers = {};
  int _currentStep = 0;
  bool _isLoading = true;
  bool _isSaving = false;
  Uint8List? _logoBytes;
  String? _logoName;

  TextEditingController _controller(String key) =>
      _controllers.putIfAbsent(key, () => TextEditingController());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSavedSettings());
  }

  Future<void> _loadSavedSettings() async {
    final provider = context.read<SchoolSettingsProvider>();
    if (context.read<UserProvider>().currentUser == null) {
      if (mounted) context.go('/role-selection');
      return;
    }
    if (provider.settings == null) await provider.loadSettings();
    if (!mounted) return;

    final settings = provider.settings;
    final configuration = settings?.configuration ?? const {};
    for (final key in _fieldLabels.keys) {
      final value = switch (key) {
        'school_name' => settings?.schoolName,
        'school_address' => settings?.schoolAddress,
        'school_phone' => settings?.schoolPhone,
        'school_email' => settings?.schoolEmail,
        'school_website' => settings?.schoolWebsite,
        'academic_session' => settings?.academicSession,
        'principal_name' => settings?.principalName,
        'registration_no' => settings?.registrationNo,
        _ => configuration[key]?.toString() ?? _defaultValue(key),
      };
      _controller(key).text = value ?? '';
    }
    _currentStep =
        (configuration['setup_step'] as num?)?.toInt().clamp(0, 3) ?? 0;
    _logoBytes = provider.schoolLogoBytes;
    _logoName = settings?.logoPath == null ? null : 'Current logo';
    setState(() => _isLoading = false);
  }

  String? _defaultValue(String key) => switch (key) {
    'currency_code' => 'PKR',
    'currency_symbol' => 'Rs',
    'time_zone' => 'Asia/Karachi',
    'date_format' => 'dd/MM/yyyy',
    'working_days' => 'Monday-Friday',
    _ => null,
  };

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true,
    );
    if (result == null || result.files.isEmpty || !mounted) return;
    final file = result.files.single;
    final extension = file.extension?.toLowerCase();
    if (!{'png', 'jpg', 'jpeg', 'webp'}.contains(extension)) {
      _showMessage('Choose a PNG, JPG, JPEG, or WebP image.');
      return;
    }
    if (file.size > 5 * 1024 * 1024) {
      _showMessage('Choose an image smaller than 5 MB.');
      return;
    }
    if (file.bytes == null) {
      _showMessage('The image could not be read. Please try another file.');
      return;
    }
    setState(() {
      _logoBytes = file.bytes;
      _logoName = file.name;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _continue() async {
    if (_currentStep < 3 && !_forms[_currentStep].currentState!.validate()) {
      return;
    }
    final finished = _currentStep == 3;
    final nextStep = finished ? 3 : _currentStep + 1;
    setState(() => _isSaving = true);
    final saved = await _saveProgress(nextStep, finished: finished);
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (!saved) {
      _showMessage('Settings could not be saved. Please try again.');
      return;
    }
    if (finished) {
      context.go('/');
    } else {
      setState(() => _currentStep = nextStep);
    }
  }

  Future<bool> _saveProgress(int step, {required bool finished}) async {
    final provider = context.read<SchoolSettingsProvider>();
    final existing = provider.settings;
    final configuration = Map<String, dynamic>.from(
      existing?.configuration ?? const {},
    );
    for (final key in _configurationKeys) {
      final value = _controller(key).text.trim();
      if (value.isEmpty) {
        configuration.remove(key);
      } else {
        configuration[key] = value;
      }
    }
    configuration
      ..['setup_in_progress'] = !finished
      ..['setup_complete'] = finished
      ..['setup_step'] = step;

    return provider.saveSettings(
      SchoolSettings(
        id: existing?.id ?? '1',
        schoolName: _controller('school_name').text.trim(),
        schoolAddress: _controller('school_address').text.trim(),
        schoolPhone: _controller('school_phone').text.trim(),
        schoolEmail: _controller('school_email').text.trim(),
        schoolWebsite: _controller('school_website').text.trim(),
        principalName: _controller('principal_name').text.trim(),
        schoolMotto: _controller('school_motto').text.trim(),
        registrationNo: _controller('registration_no').text.trim(),
        academicSession: _controller('academic_session').text.trim(),
        logoPath: existing?.logoPath,
        stampPath: existing?.stampPath,
        examPassPercentage: existing?.examPassPercentage ?? 40,
        logoBytes: _logoBytes,
        stampBytes: existing?.stampBytes,
        configuration: configuration,
      ),
    );
  }

  Widget _buildField(String key) {
    final isSchoolName = key == 'school_name';
    final isDescription = key == 'description';
    return TextFormField(
      controller: _controller(key),
      maxLines: isDescription ? 3 : 1,
      keyboardType: key == 'school_email'
          ? TextInputType.emailAddress
          : (key.contains('phone') || key == 'whatsapp_number'
                ? TextInputType.phone
                : TextInputType.text),
      decoration: InputDecoration(
        labelText: _fieldLabels[key],
        hintText: _hintFor(key),
        suffix: isSchoolName ? const Text('*') : null,
        filled: true,
        fillColor: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.22),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      validator: (value) {
        if (isSchoolName && (value == null || value.trim().isEmpty)) {
          return 'School name is required';
        }
        if (key == 'school_email' &&
            value != null &&
            value.trim().isNotEmpty &&
            !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())) {
          return 'Enter a valid email address';
        }
        return null;
      },
    );
  }

  String? _hintFor(String key) {
    if (key.contains('date')) return 'YYYY-MM-DD';
    if (key == 'currency_code') return 'PKR';
    if (key == 'currency_symbol') return 'Rs';
    if (key == 'school_type') return 'Private, government, or academy';
    if (key == 'education_level')
      return 'Primary, secondary, or higher secondary';
    if (key == 'available_classes') return 'Comma-separated class names';
    if (key == 'available_sections') return 'Comma-separated section names';
    if (key == 'time_zone') return 'e.g. Asia/Karachi';
    return null;
  }

  Widget _buildStepContent(int index) {
    final step = _setupSteps[index];
    if (index == 3) return _buildReview();
    return Form(
      key: _forms[index],
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 850
              ? 3
              : (constraints.maxWidth >= 540 ? 2 : 1);
          final fieldWidth =
              (constraints.maxWidth - (columns - 1) * 14) / columns;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 2,
                children: [
                  for (final key in step.keys)
                    SizedBox(width: fieldWidth, child: _buildField(key)),
                ],
              ),
              if (index == 0) ...[
                const SizedBox(height: 12),
                _buildLogoPicker(),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildLogoPicker() => Row(
    children: [
      if (_logoBytes != null)
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            _logoBytes!,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
          ),
        )
      else
        const Icon(Icons.school_rounded, size: 40),
      const SizedBox(width: 12),
      Expanded(child: Text(_logoName ?? 'School logo (optional)')),
      OutlinedButton.icon(
        onPressed: _isSaving ? null : _pickLogo,
        icon: const Icon(Icons.upload_rounded),
        label: const Text('Upload'),
      ),
    ],
  );

  Widget _buildReview() {
    final keys = [
      'school_name',
      'school_address',
      'school_phone',
      'school_email',
      'academic_session',
      'currency_code',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_setupSteps[3].description),
        const SizedBox(height: 8),
        for (final key in keys)
          ListTile(
            dense: true,
            title: Text(_fieldLabels[key]!),
            subtitle: Text(
              _controller(key).text.trim().isEmpty
                  ? 'Not provided'
                  : _controller(key).text.trim(),
            ),
          ),
        ListTile(
          dense: true,
          title: const Text('School Logo'),
          subtitle: Text(_logoName ?? 'Not provided'),
        ),
        const SizedBox(height: 8),
        Text(
          'You can change these settings later from Project Settings.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 700;
    return Scaffold(
      backgroundColor: AppTokens.background,
      appBar: AppBar(
        toolbarHeight: 60,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                'Set Up Your School',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        automaticallyImplyLeading: false,
        actions: [
          TextButton.icon(
            onPressed: () {
              context.read<UserProvider>().logout(context);
              context.go('/role-selection');
            },
            icon: const Icon(Icons.logout_rounded),
            label: isCompact ? const SizedBox.shrink() : const Text('Sign out'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Card(
                margin: EdgeInsets.symmetric(
                  horizontal: isCompact ? 8 : 20,
                  vertical: isCompact ? 8 : 16,
                ),
                elevation: 1,
                color: theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: theme.dividerColor.withValues(alpha: 0.6),
                  ),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        isCompact ? 16 : 28,
                        18,
                        isCompact ? 16 : 28,
                        4,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'A few details to personalize your workspace',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Your progress is saved after each step. You can update these settings later.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Stepper(
                        type: isCompact
                            ? StepperType.vertical
                            : StepperType.horizontal,
                        currentStep: _currentStep,
                        onStepTapped: (step) {
                          if (step < _currentStep)
                            setState(() => _currentStep = step);
                        },
                        onStepContinue: _isSaving ? null : _continue,
                        onStepCancel: _currentStep == 0
                            ? null
                            : () => setState(() => _currentStep--),
                        controlsBuilder: (context, details) => Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 12),
                          child: Row(
                            children: [
                              FilledButton(
                                onPressed: _isSaving
                                    ? null
                                    : details.onStepContinue,
                                child: _isSaving
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        _currentStep == 3
                                            ? 'Finish Setup'
                                            : 'Save and Continue',
                                      ),
                              ),
                              if (_currentStep > 0) ...[
                                const SizedBox(width: 12),
                                OutlinedButton(
                                  onPressed: _isSaving
                                      ? null
                                      : details.onStepCancel,
                                  child: const Text('Back'),
                                ),
                              ],
                            ],
                          ),
                        ),
                        steps: [
                          for (
                            var index = 0;
                            index < _setupSteps.length;
                            index++
                          )
                            Step(
                              title: Text(_setupSteps[index].title),
                              isActive: index <= _currentStep,
                              state: index < _currentStep
                                  ? StepState.complete
                                  : StepState.indexed,
                              content: _buildStepContent(index),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
