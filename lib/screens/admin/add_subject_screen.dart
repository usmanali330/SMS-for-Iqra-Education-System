import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class AddSubjectScreen extends StatefulWidget {
  const AddSubjectScreen({super.key});

  @override
  State<AddSubjectScreen> createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _subjectNameController = TextEditingController();
  final _subjectCodeController = TextEditingController();

  String? _selectedType;
  final List<String> _types = ['Theory', 'Practical', 'Both'];

  @override
  void dispose() {
    _subjectNameController.dispose();
    _subjectCodeController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Subject added successfully!'),
            backgroundColor: AppTokens.success,
          ),
        );
        context.go('/administrator');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const LoadingWidget()
        : SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ModuleHeader(
                    title: 'Add Subject',
                    subtitle: 'Define a new subject for the curriculum',
                    showBackButton: true,
                    onBackTap: () => context.go('/administrator'),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  CustomTextField(
                    label: 'Subject Name',
                    controller: _subjectNameController,
                    hint: 'e.g. Mathematics',
                    required: true,
                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    label: 'Subject Code',
                    controller: _subjectCodeController,
                    hint: 'e.g. MATH-101',
                    required: true,
                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomDropdown<String>(
                    label: 'Subject Type',
                    value: _selectedType,
                    items: _types,
                    itemLabelBuilder: (v) => v,
                    onChanged: (v) => setState(() => _selectedType = v),
                    required: true,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  PrimaryButton(
                    label: 'Add Subject',
                    onPressed: _submitForm,
                    width: ResponsiveSize.isMobile(context)
                        ? double.infinity
                        : 200,
                  ),
                ],
              ),
            ),
          );
  }
}
