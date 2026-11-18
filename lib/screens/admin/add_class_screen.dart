import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class AddClassScreen extends StatefulWidget {
  const AddClassScreen({super.key});

  @override
  State<AddClassScreen> createState() => _AddClassScreenState();
}

class _AddClassScreenState extends State<AddClassScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _classNameController = TextEditingController();
  final _classCodeController = TextEditingController();
  final _capacityController = TextEditingController();
  final _roomNumberController = TextEditingController();

  String? _selectedCategory;
  final List<String> _categories = [
    'Primary',
    'Middle',
    'Secondary',
    'Higher Secondary',
  ];

  @override
  void dispose() {
    _classNameController.dispose();
    _classCodeController.dispose();
    _capacityController.dispose();
    _roomNumberController.dispose();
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
            content: Text('Class added successfully!'),
            backgroundColor: AppTokens.success,
          ),
        );
        Navigator.of(context).pop();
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
                  const ModuleHeader(
                    title: 'Add Class',
                    subtitle: 'Define a new class and its parameters',
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  CustomTextField(
                    label: 'Class Name',
                    controller: _classNameController,
                    hint: 'e.g. Grade 10',
                    required: true,
                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    label: 'Class Code',
                    controller: _classCodeController,
                    hint: 'e.g. G10-2024',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomDropdown<String>(
                    label: 'Category',
                    value: _selectedCategory,
                    items: _categories,
                    itemLabelBuilder: (v) => v,
                    onChanged: (v) => setState(() => _selectedCategory = v),
                    required: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildResponsiveRow([
                    CustomTextField(
                      label: 'Capacity',
                      controller: _capacityController,
                      keyboardType: TextInputType.number,
                      hint: 'Max students',
                    ),
                    CustomTextField(
                      label: 'Room Number',
                      controller: _roomNumberController,
                      hint: 'e.g. 101',
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.xxl),
                  PrimaryButton(
                    label: 'Create Class',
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

  Widget _buildResponsiveRow(List<Widget> children) {
    if (ResponsiveSize.isMobile(context)) {
      return Column(
        children: children
            .map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: c,
              ),
            )
            .toList(),
      );
    }
    return Row(
      children: children
          .map(
            (c) => Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: c,
              ),
            ),
          )
          .toList(),
    );
  }
}
