import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';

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
          _selectedLogoPath = settings.schoolLogoPath;
          _selectedLogoName = settings.schoolLogoPath;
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

  void _saveSettings() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSaving = true;
      });

      // Simulate API call
      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;

        final settings = SchoolSettings(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          schoolName: _schoolNameController.text,
          schoolAddress: _schoolAddressController.text,
          schoolEmail: _schoolEmailController.text,
          schoolPhone: _schoolPhoneController.text,
          examPassPercentage: int.parse(_examPassPercentageController.text),
          schoolLogoPath: _selectedLogoPath,
        );

        final settingsProvider = context.read<SchoolSettingsProvider>();
        settingsProvider.updateSettings(settings);
        settingsProvider.updateSchoolLogoBytes(_selectedLogoBytes);

        setState(() {
          _isSaving = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved successfully!')),
        );
      });
    }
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (!isMobile)
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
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
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: CustomTextField(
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
                          ),
                        ],
                      )
                    else
                      Column(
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
                          const SizedBox(height: AppSpacing.lg),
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
                        ],
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    if (!isMobile)
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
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
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: CustomTextField(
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
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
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
                          const SizedBox(height: AppSpacing.lg),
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
                        ],
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    if (!isMobile)
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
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
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(child: _buildLogoPicker(context)),
                        ],
                      )
                    else
                      Column(
                        children: [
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
                          const SizedBox(height: AppSpacing.lg),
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
        ],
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
                    ? AppTheme.accentTeal.withValues(alpha: 0.65)
                    : AppTheme.border,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _selectedLogoBytes == null
                      ? const Icon(
                          Icons.upload_file_rounded,
                          color: AppTheme.primaryBlue,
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
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                const Icon(Icons.edit_rounded, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
