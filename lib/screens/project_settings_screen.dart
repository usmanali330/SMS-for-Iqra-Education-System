import 'dart:typed_data';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';
import '../../database/database_helper.dart';
import '../../repositories/settings_repository.dart';
import '../../services/model_mappers.dart';


class ProjectSettingsScreen extends StatefulWidget {
  const ProjectSettingsScreen({super.key});

  @override
  State<ProjectSettingsScreen> createState() => _ProjectSettingsScreenState();
}

class _ProjectSettingsScreenState extends State<ProjectSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _schoolNameController;
  late TextEditingController _schoolAddressController;
  late TextEditingController _schoolEmailController;
  late TextEditingController _schoolPhoneController;
  late TextEditingController _examPassPercentageController;

  String? _selectedLogoPath;
  String? _selectedLogoName;
  Uint8List? _selectedLogoBytes;
  bool _isSaving = false;
  bool _isDbActionLoading = false;

  @override
  void initState() {
    super.initState();
    _schoolNameController = TextEditingController();
    _schoolAddressController = TextEditingController();
    _schoolEmailController = TextEditingController();
    _schoolPhoneController = TextEditingController();
    _examPassPercentageController = TextEditingController(text: '40');

    // Load current settings if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = context.read<SchoolSettingsProvider>().settings;
      if (settings != null) {
        _schoolNameController.text = settings.schoolName;
        _schoolAddressController.text = settings.schoolAddress;
        _schoolEmailController.text = settings.schoolEmail;
        _schoolPhoneController.text = settings.schoolPhone;
        _examPassPercentageController.text = settings.examPassPercentage
            .toString();
        setState(() {
          _selectedLogoPath = settings.logoPath;
          _selectedLogoName = settings.logoPath;
        });
      }
    });
  }

  Future<void> _pickLogo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;
    if (!mounted) return;

    final file = result.files.single;
    setState(() {
      _selectedLogoPath = file.path ?? file.name;
      _selectedLogoName = file.name;
      _selectedLogoBytes = file.bytes;
    });
    context.read<SchoolSettingsProvider>().updateSchoolLogoBytes(file.bytes);
  }

  @override
  void dispose() {
    _schoolNameController.dispose();
    _schoolAddressController.dispose();
    _schoolEmailController.dispose();
    _schoolPhoneController.dispose();
    _examPassPercentageController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final settingsProvider = context.read<SchoolSettingsProvider>();
    final existing = settingsProvider.settings;
    final settings = SchoolSettings(
      id: existing?.id ?? '1',
      schoolName: _schoolNameController.text.trim(),
      schoolAddress: _schoolAddressController.text.trim(),
      schoolEmail: _schoolEmailController.text.trim(),
      schoolPhone: _schoolPhoneController.text.trim(),
      schoolWebsite: '',
      principalName: '',
      schoolMotto: '',
      registrationNo: '',
      academicSession: '',
      examPassPercentage: int.parse(_examPassPercentageController.text),
      logoPath: _selectedLogoPath,
    );

    try {
      await SettingsRepository().updateSettings(settings);
      if (!mounted) return;
      settingsProvider.updateSettings(settings);
      settingsProvider.updateSchoolLogoBytes(_selectedLogoBytes);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save settings: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // Database Management Actions
  Future<void> _handleDbAction(String action) async {
    bool confirm = await _showConfirmDialog(action);
    if (!confirm) return;

    setState(() => _isDbActionLoading = true);
    final dbHelper = DatabaseHelper();
    String message = "";

    try {
      switch (action) {
        case 'seed':
          await dbHelper.seedDemoData();
          message = "Demo data seeded successfully!";
          break;
        case 'clear':
          await dbHelper.clearDatabase();
          message = "Database cleared successfully!";
          break;
        case 'reset':
          await dbHelper.resetDatabase();
          message = "Database reset and seeded successfully!";
          break;
        case 'backup':
          String path = await dbHelper.backupDatabase();
          message = "Backup created at: $path";
          break;
        case 'export':
          String path = await dbHelper.backupDatabase();
          if (File(path).existsSync()) {
            await Share.shareXFiles([XFile(path)], text: 'School ERP Database Export');
            message = "Database exported successfully!";
          } else {
            message = "Export failed: File not found";
          }
          break;
        case 'restore':
          FilePickerResult? result = await FilePicker.platform.pickFiles();
          if (result != null) {
            bool success = await dbHelper.restoreDatabase(result.files.single.path!);
            message = success ? "Database restored successfully!" : "Restore failed!";
          } else {
            message = "Restore cancelled";
          }
          break;
      }
    } catch (e) {
      message = "Error: $e";
    }

    if (mounted) {
      setState(() => _isDbActionLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<bool> _showConfirmDialog(String action) async {
    String title = "Confirm Action";
    String content = "Are you sure you want to proceed?";
    
    if (action == 'clear' || action == 'reset') {
      title = "DANGER: High Risk Action";
      content = "This will DELETE all your current data. This action cannot be undone. Are you absolutely sure?";
    }

    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(content),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(action == 'clear' || action == 'reset' ? "PROCEED" : "Yes"),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Project Settings',
            subtitle: 'Configure school and system preferences',
            showBackButton: true,
            onBackTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: AppSpacing.xl),
          
          // School Settings Section
          _buildSectionTitle('School Information'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    AdaptiveFormGrid(
                      children: [
                        CustomTextField(
                          label: 'School Name',
                          hint: 'Enter school name',
                          controller: _schoolNameController,
                          required: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'School name is required';
                            }
                            return null;
                          },
                        ),
                        CustomTextField(
                          label: 'School Address',
                          hint: 'Enter school address',
                          controller: _schoolAddressController,
                          required: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'School address is required';
                            }
                            return null;
                          },
                        ),
                        CustomTextField(
                          label: 'School Email',
                          hint: 'Enter school email',
                          controller: _schoolEmailController,
                          keyboardType: TextInputType.emailAddress,
                          required: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'School email is required';
                            }
                            if (!value.isValidEmail()) {
                              return 'Enter a valid email';
                            }
                            return null;
                          },
                        ),
                        CustomTextField(
                          label: 'School Phone',
                          hint: 'Enter school phone',
                          controller: _schoolPhoneController,
                          keyboardType: TextInputType.phone,
                          required: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'School phone is required';
                            }
                            return null;
                          },
                        ),
                        CustomTextField(
                          label: 'Exam Pass Percentage',
                          hint: 'Enter pass percentage',
                          controller: _examPassPercentageController,
                          keyboardType: TextInputType.number,
                          required: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Pass percentage is required';
                            }
                            final percentage = int.tryParse(value);
                            if (percentage == null ||
                                percentage < 0 ||
                                percentage > 100) {
                              return 'Enter a valid percentage (0-100)';
                            }
                            return null;
                          },
                        ),
                        _buildLogoPicker(context),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    PrimaryButton(
                      label: 'Save Settings',
                      onPressed: _saveSettings,
                      isLoading: _isSaving,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: AppSpacing.xl),
          
          // Database Management Section
          _buildSectionTitle('Database Management'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  if (_isDbActionLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.md),
                      child: LinearProgressIndicator(),
                    ),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      _buildToolButton(
                        label: 'Seed Demo Data',
                        icon: Icons.data_array_rounded,
                        color: Colors.blue,
                        onTap: () => _handleDbAction('seed'),
                      ),
                      _buildToolButton(
                        label: 'Clear Database',
                        icon: Icons.delete_sweep_rounded,
                        color: Colors.orange,
                        onTap: () => _handleDbAction('clear'),
                      ),
                      _buildToolButton(
                        label: 'Reset Database',
                        icon: Icons.restart_alt_rounded,
                        color: Colors.red,
                        onTap: () => _handleDbAction('reset'),
                      ),
                      _buildToolButton(
                        label: 'Backup Database',
                        icon: Icons.backup_rounded,
                        color: Colors.green,
                        onTap: () => _handleDbAction('backup'),
                      ),
                      _buildToolButton(
                        label: 'Export Database',
                        icon: Icons.ios_share_rounded,
                        color: Colors.teal,
                        onTap: () => _handleDbAction('export'),
                      ),
                      _buildToolButton(
                        label: 'Restore Database',
                        icon: Icons.settings_backup_restore_rounded,
                        color: Colors.purple,
                        onTap: () => _handleDbAction('restore'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md, left: AppSpacing.xs),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }

  Widget _buildToolButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 180,
      child: ElevatedButton.icon(
        onPressed: _isDbActionLoading ? null : onTap,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.1),
          foregroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          side: BorderSide(color: color.withValues(alpha: 0.5)),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildLogoPicker(BuildContext context) {
    final theme = Theme.of(context);
    final hasLogo = _selectedLogoPath != null || _selectedLogoBytes != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('School Logo', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        InkWell(
          onTap: _pickLogo,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: hasLogo
                    ? theme.colorScheme.primary.withValues(alpha: 0.5)
                    : theme.dividerColor,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _selectedLogoBytes == null
                      ? Icon(
                          Icons.upload_file_rounded,
                          color: theme.colorScheme.primary,
                        )
                      : Image.memory(_selectedLogoBytes!, fit: BoxFit.cover),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasLogo
                            ? (_selectedLogoName ?? 'Logo selected')
                            : 'Choose school logo',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hasLogo
                            ? 'Tap to replace logo'
                            : 'PNG, JPG, or WebP image',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.edit_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
