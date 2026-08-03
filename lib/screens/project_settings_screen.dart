import 'dart:typed_data';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../database/database_helper.dart';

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
  late TextEditingController _schoolWebsiteController;
  late TextEditingController _principalNameController;
  late TextEditingController _schoolMottoController;
  late TextEditingController _registrationNoController;
  late TextEditingController _academicSessionController;
  late TextEditingController _examPassPercentageController;

  String? _selectedLogoPath;
  String? _selectedLogoName;
  Uint8List? _selectedLogoBytes;
  String? _selectedStampPath;
  String? _selectedStampName;
  Uint8List? _selectedStampBytes;
  bool _isSaving = false;
  bool _isDbActionLoading = false;

  String _dbPath = "Loading...";
  String _dbSize = "Loading...";

  @override
  void initState() {
    super.initState();
    _schoolNameController = TextEditingController();
    _schoolAddressController = TextEditingController();
    _schoolEmailController = TextEditingController();
    _schoolPhoneController = TextEditingController();
    _schoolWebsiteController = TextEditingController();
    _principalNameController = TextEditingController();
    _schoolMottoController = TextEditingController();
    _registrationNoController = TextEditingController();
    _academicSessionController = TextEditingController();
    _examPassPercentageController = TextEditingController(text: '40');

    // Load current settings if available
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final dbHelper = DatabaseHelper();
    final path = await dbHelper.getDatabasePath();
    final info = await dbHelper.getDatabaseInfo();

    if (mounted) {
      setState(() {
        _dbPath = path;
        _dbSize = info['sizeFormatted'] ?? '0 B';
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = context.read<SchoolSettingsProvider>().settings;
      if (settings != null) {
        _schoolNameController.text = settings.schoolName;
        _schoolAddressController.text = settings.schoolAddress;
        _schoolEmailController.text = settings.schoolEmail;
        _schoolPhoneController.text = settings.schoolPhone;
        _schoolWebsiteController.text = settings.schoolWebsite;
        _principalNameController.text = settings.principalName;
        _schoolMottoController.text = settings.schoolMotto;
        _registrationNoController.text = settings.registrationNo;
        _academicSessionController.text = settings.academicSession;
        _examPassPercentageController.text = settings.examPassPercentage.toString();
        setState(() {
          _selectedLogoPath = settings.logoPath;
          _selectedLogoName = settings.logoPath != null ? 'Current Logo' : null;
          _selectedStampPath = settings.stampPath;
          _selectedStampName = settings.stampPath != null ? 'Current Stamp' : null;
        });
      }
    });
  }

  Future<void> _pickLogo() async {
    try {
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

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Logo selected successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to pick image: $e'),
          backgroundColor: Colors.red,
        ),
      );
      debugPrint('File picker error: $e');
    }
  }

  Future<void> _pickStamp() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result == null || result.files.isEmpty) return;
      if (!mounted) return;

      final file = result.files.single;
      setState(() {
        _selectedStampPath = file.path ?? file.name;
        _selectedStampName = file.name;
        _selectedStampBytes = file.bytes;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Stamp selected successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to pick image: $e'),
          backgroundColor: Colors.red,
        ),
      );
      debugPrint('File picker error: $e');
    }
  }

  @override
  void dispose() {
    _schoolNameController.dispose();
    _schoolAddressController.dispose();
    _schoolEmailController.dispose();
    _schoolPhoneController.dispose();
    _schoolWebsiteController.dispose();
    _principalNameController.dispose();
    _schoolMottoController.dispose();
    _registrationNoController.dispose();
    _academicSessionController.dispose();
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
      schoolWebsite: _schoolWebsiteController.text.trim(),
      principalName: _principalNameController.text.trim(),
      schoolMotto: _schoolMottoController.text.trim(),
      registrationNo: _registrationNoController.text.trim(),
      academicSession: _academicSessionController.text.trim(),
      examPassPercentage:
          int.tryParse(_examPassPercentageController.text) ?? 40,
      logoPath: _selectedLogoPath,
      stampPath: _selectedStampPath,
      logoBytes: _selectedLogoBytes,
      stampBytes: _selectedStampBytes,
    );

    try {
      final saved = await settingsProvider.saveSettings(settings);
      if (!mounted) return;
      if (!saved) {
        throw StateError(
          settingsProvider.error ?? 'Settings could not be saved',
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save settings: $e')));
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
          message = "Backup created successfully at:\n$path";
          break;
        case 'open_folder':
          String path = await dbHelper.getDatabasePath();
          String folderPath = File(path).parent.path;
          if (Platform.isWindows) {
            await Process.run('explorer.exe', [folderPath]);
            message = "Opening database folder...";
          } else {
            message = "Action not supported on this platform";
          }
          break;
        case 'export':
          String path = await dbHelper.backupDatabase();
          if (File(path).existsSync()) {
            await Share.shareXFiles([
              XFile(path),
            ], text: 'School ERP Database Export');
            message = "Database exported successfully!";
          } else {
            message = "Export failed: File not found";
          }
          break;
        case 'restore':
          try {
            FilePickerResult? result = await FilePicker.platform.pickFiles();
            if (result != null) {
              bool success = await dbHelper.restoreDatabase(
                result.files.single.path!,
              );
              message = success
                  ? "Database restored successfully!"
                  : "Restore failed!";
            } else {
              message = "Restore cancelled";
            }
          } catch (e) {
            message =
                "File picker not available on this platform. Please use mobile or web version.";
            debugPrint('File picker error during restore: $e');
          }
          break;
      }
    } catch (e) {
      message = "Error: $e";
    }

    if (mounted) {
      setState(() => _isDbActionLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<bool> _showConfirmDialog(String action) async {
    String title = "Confirm Action";
    String content = "Are you sure you want to proceed?";

    if (action == 'clear' || action == 'reset') {
      title = "DANGER: High Risk Action";
      content =
          "This will DELETE all your current data. This action cannot be undone. Are you absolutely sure?";
    }

    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(content),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  action == 'clear' || action == 'reset' ? "PROCEED" : "Yes",
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Project Settings',
            subtitle: 'Configure school and system preferences',
            showBackButton: true,
            onBackTap: () {
              // Safe navigation - check if we can pop
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                // If can't pop, navigate to home
                Navigator.of(context).pushReplacementNamed('/');
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          if (!Platform.isWindows) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: Colors.orange,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Expanded(
                    child: Text(
                      'File picker is not supported on Windows desktop. Use mobile or web version to upload logo/stamp.',
                      style: TextStyle(color: Colors.orange, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],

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
                          label: 'Principal Name',
                          hint: 'Enter principal name',
                          controller: _principalNameController,
                        ),
                        CustomTextField(
                          label: 'Registration Number',
                          hint: 'Enter registration number',
                          controller: _registrationNoController,
                        ),
                        CustomTextField(
                          label: 'Academic Session',
                          hint: 'e.g. 2023-2024',
                          controller: _academicSessionController,
                        ),
                        CustomTextField(
                          label: 'School Website',
                          hint: 'Enter school website',
                          controller: _schoolWebsiteController,
                        ),
                        CustomTextField(
                          label: 'School Motto',
                          hint: 'Enter school motto',
                          controller: _schoolMottoController,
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
                        _buildStampPicker(context),
                        // Note: File upload is disabled on Windows desktop
                        // Logo and Stamp will be set via database seeding or configuration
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

          // Database Information & Management Section
          _buildSectionTitle('Database Management'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Database Stats
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow(Icons.storage_rounded, 'Database Path:', _dbPath),
                        const Divider(),
                        _buildInfoRow(Icons.data_usage_rounded, 'Database Size:', _dbSize),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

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
                        label: 'Open DB Folder',
                        icon: Icons.folder_open_rounded,
                        color: Colors.blueGrey,
                        onTap: () => _handleDbAction('open_folder'),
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

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: AppSpacing.md),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: SelectableText(
            value,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontFamily: 'monospace',
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: AppSpacing.md,
        left: AppSpacing.xs,
      ),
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
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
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
                  child: _selectedLogoBytes != null
                      ? Image.memory(_selectedLogoBytes!, fit: BoxFit.cover)
                      : (_selectedLogoPath != null &&
                            _selectedLogoPath!.startsWith('http'))
                      ? Image.network(_selectedLogoPath!, fit: BoxFit.cover)
                      : (_selectedLogoPath != null &&
                            File(_selectedLogoPath!).existsSync())
                      ? Image.file(File(_selectedLogoPath!), fit: BoxFit.cover)
                      : Icon(
                          Icons.upload_file_rounded,
                          color: theme.colorScheme.primary,
                        ),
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

  Widget _buildStampPicker(BuildContext context) {
    final theme = Theme.of(context);
    final hasStamp = _selectedStampPath != null || _selectedStampBytes != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('School Stamp', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        InkWell(
          onTap: _pickStamp,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: hasStamp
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
                  child: _selectedStampBytes != null
                      ? Image.memory(_selectedStampBytes!, fit: BoxFit.cover)
                      : (_selectedStampPath != null &&
                            _selectedStampPath!.startsWith('http'))
                      ? Image.network(_selectedStampPath!, fit: BoxFit.cover)
                      : (_selectedStampPath != null &&
                            File(_selectedStampPath!).existsSync())
                      ? Image.file(File(_selectedStampPath!), fit: BoxFit.cover)
                      : Icon(
                          Icons.approval_rounded,
                          color: theme.colorScheme.primary,
                        ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasStamp
                            ? (_selectedStampName ?? 'Stamp selected')
                            : 'Choose school stamp',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hasStamp
                            ? 'Tap to replace stamp'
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
