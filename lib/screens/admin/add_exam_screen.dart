import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class AddExamScreen extends StatefulWidget {
  const AddExamScreen({super.key});

  @override
  State<AddExamScreen> createState() => _AddExamScreenState();
}

class _AddExamScreenState extends State<AddExamScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _examTitleController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Exam schedule created!'),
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
                children: [
                  ModuleHeader(
                    title: 'Create Exam',
                    subtitle: 'Define new exam terms and dates',
                    showBackButton: true,
                    onBackTap: () => context.go('/administrator'),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  CustomTextField(
                    label: 'Exam Title',
                    controller: _examTitleController,
                    hint: 'e.g. Final Term 2024',
                    required: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildDatePicker(
                    'Start Date',
                    _startDate,
                    (d) => setState(() => _startDate = d),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildDatePicker(
                    'End Date',
                    _endDate,
                    (d) => setState(() => _endDate = d),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  PrimaryButton(
                    label: 'Save Schedule',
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

  Widget _buildDatePicker(
    String label,
    DateTime? date,
    Function(DateTime) onSelect,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: AppTokens.space8),
        InkWell(
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime(2030),
            );
            if (d != null) onSelect(d);
          },
          child: Container(
            padding: const EdgeInsets.all(AppTokens.space12),
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.mediumGray),
              borderRadius: BorderRadius.circular(AppTokens.radius10),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, size: 20),
                const SizedBox(width: AppTokens.space8),
                Text(
                  date == null
                      ? 'Select Date'
                      : DateTimeHelper.formatDate(date),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
