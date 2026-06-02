import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class AddFeeScreen extends StatefulWidget {
  const AddFeeScreen({super.key});

  @override
  State<AddFeeScreen> createState() => _AddFeeScreenState();
}

class _AddFeeScreenState extends State<AddFeeScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedStudent;
  String? _selectedFeeType = 'Tuition Fee';
  String? _selectedMonth = 'May 2026';
  
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController(text: '10/05/2026');
  final TextEditingController _remarksController = TextEditingController();

  final List<String> _feeTypes = [
    'Tuition Fee',
    'Admission Fee',
    'Examination Fee',
    'Library Fee',
    'Transport Fee',
    'Other',
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _dueDateController.dispose();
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
              const ModuleHeader(
                title: 'Assign Student Fee',
                subtitle: 'Generate a new fee record for a student.',
              ),
              const SizedBox(height: AppSpacing.xl),
              Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fee Details',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          CustomDropdown<String>(
                            label: 'Student',
                            hint: 'Search Student',
                            value: _selectedStudent,
                            items: const ['John Doe (101)', 'Jane Smith (102)', 'Bob Wilson (103)'],
                            itemLabelBuilder: (v) => v,
                            onChanged: (v) => setState(() => _selectedStudent = v),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _buildResponsiveRow([
                            CustomDropdown<String>(
                              label: 'Fee Type',
                              value: _selectedFeeType,
                              items: _feeTypes,
                              itemLabelBuilder: (v) => v,
                              onChanged: (v) => setState(() => _selectedFeeType = v),
                            ),
                            CustomDropdown<String>(
                              label: 'For Month',
                              value: _selectedMonth,
                              items: const ['April 2026', 'May 2026', 'June 2026'],
                              itemLabelBuilder: (v) => v,
                              onChanged: (v) => setState(() => _selectedMonth = v),
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.lg),
                          _buildResponsiveRow([
                            CustomTextField(
                              controller: _amountController,
                              label: 'Amount',
                              hint: '0.00',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.currency_rupee,
                              required: true,
                            ),
                            CustomTextField(
                              controller: _dueDateController,
                              label: 'Due Date',
                              hint: 'DD/MM/YYYY',
                              prefixIcon: Icons.calendar_today_rounded,
                              required: true,
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.lg),
                          CustomTextField(
                            controller: _remarksController,
                            label: 'Remarks/Notes',
                            hint: 'e.g. Discount applied for sibling',
                            maxLines: 2,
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
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: AppSpacing.md),
        ],
        PrimaryButton(
          label: 'Create Fee Entry',
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fee record created successfully!')),
              );
              Navigator.pop(context);
            }
          },
          width: isMobile ? double.infinity : 200,
        ),
      ],
    );
  }
}
