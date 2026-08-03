import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class AddResultScreen extends StatefulWidget {
  const AddResultScreen({super.key});

  @override
  State<AddResultScreen> createState() => _AddResultScreenState();
}

class _AddResultScreenState extends State<AddResultScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedExam;
  String? _selectedClass;
  String? _selectedSection;
  String? _selectedSubject;
  String? _selectedStudent;

  final TextEditingController _obtainedMarksController = TextEditingController();
  final TextEditingController _totalMarksController = TextEditingController(text: '100');
  final TextEditingController _remarksController = TextEditingController();

  @override
  void dispose() {
    _obtainedMarksController.dispose();
    _totalMarksController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ModuleHeader(
                title: 'Add Student Result',
                subtitle: 'Enter examination marks for individual students.',
                showBackButton: true,
                onBackTap: () => context.go('/administrator'),
              ),
              const SizedBox(height: AppSpacing.xl),
              Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Result Information',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _buildResponsiveRow([
                            CustomDropdown<String>(
                              label: 'Examination',
                              hint: 'Select Exam',
                              value: _selectedExam,
                              items: const ['Final Term 2024', 'Mid Term 2024', 'Monthly Test - May'],
                              itemLabelBuilder: (v) => v,
                              onChanged: (v) => setState(() => _selectedExam = v),
                            ),
                            CustomDropdown<String>(
                              label: 'Student',
                              hint: 'Select Student',
                              value: _selectedStudent,
                              items: const ['John Doe (101)', 'Jane Smith (102)', 'Bob Wilson (103)'],
                              itemLabelBuilder: (v) => v,
                              onChanged: (v) => setState(() => _selectedStudent = v),
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.lg),
                          _buildResponsiveRow([
                            CustomDropdown<String>(
                              label: 'Class',
                              hint: 'Select Class',
                              value: _selectedClass,
                              items: const ['10th', '9th', '8th'],
                              itemLabelBuilder: (v) => v,
                              onChanged: (v) => setState(() => _selectedClass = v),
                            ),
                            CustomDropdown<String>(
                              label: 'Section',
                              hint: 'Select Section',
                              value: _selectedSection,
                              items: const ['A', 'B', 'C'],
                              itemLabelBuilder: (v) => v,
                              onChanged: (v) => setState(() => _selectedSection = v),
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.lg),
                          _buildResponsiveRow([
                            CustomDropdown<String>(
                              label: 'Subject',
                              hint: 'Select Subject',
                              value: _selectedSubject,
                              items: const ['Mathematics', 'Physics', 'Chemistry', 'English'],
                              itemLabelBuilder: (v) => v,
                              onChanged: (v) => setState(() => _selectedSubject = v),
                            ),
                            const SizedBox.shrink(), // Spacer for alignment
                          ]),
                          const Divider(height: AppSpacing.xxl),
                          Text(
                            'Marks Entry',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _buildResponsiveRow([
                            CustomTextField(
                              controller: _obtainedMarksController,
                              label: 'Obtained Marks',
                              hint: '0',
                              keyboardType: TextInputType.number,
                              required: true,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Required';
                                final marks = double.tryParse(v);
                                if (marks == null) return 'Invalid number';
                                final total = double.tryParse(_totalMarksController.text);
                                if (total != null && marks > total) return 'Cannot exceed total';
                                return null;
                              },
                            ),
                            CustomTextField(
                              controller: _totalMarksController,
                              label: 'Total Marks',
                              hint: '100',
                              keyboardType: TextInputType.number,
                              required: true,
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.lg),
                          CustomTextField(
                            controller: _remarksController,
                            label: 'Remarks',
                            hint: 'e.g. Excellent performance',
                            maxLines: 3,
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                          _buildFormActions(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResponsiveRow(List<Widget> children) {
    if (ResponsiveSize.isMobile(context)) {
      return Column(
        children: children.map((c) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: c,
        )).toList(),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children.map((c) => Expanded(
        child: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.md),
          child: c,
        ),
      )).toList(),
    );
  }

  Widget _buildFormActions() {
    final bool isMobile = ResponsiveSize.isMobile(context);
    return Row(
      mainAxisAlignment: isMobile ? MainAxisAlignment.center : MainAxisAlignment.end,
      children: [
        if (!isMobile) ...[
          OutlinedButton(
            onPressed: () => context.go('/administrator'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: AppSpacing.md),
        ],
        PrimaryButton(
          label: 'Submit Result',
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Result saved successfully!')),
              );
              context.go('/administrator');
            }
          },
          width: isMobile ? double.infinity : 200,
        ),
      ],
    );
  }
}
