import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/teacher_model.dart';
import '../../providers/accounting_provider.dart';
import '../../services/settings_service.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class ManageSalaryRecordsScreen extends StatefulWidget {
  const ManageSalaryRecordsScreen({super.key});

  @override
  State<ManageSalaryRecordsScreen> createState() =>
      _ManageSalaryRecordsScreenState();
}

class _ManageSalaryRecordsScreenState extends State<ManageSalaryRecordsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AccountingProvider>().fetchSalaryDashboard();
      }
    });
  }

  Future<void> _showPayoutDialog(TeacherModel teacher) async {
    final amountController = TextEditingController(
      text: (teacher.salary ?? 0).toStringAsFixed(0),
    );
    final now = DateTime.now();
    final month = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Record Salary — ${teacher.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Month: $month'),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixText: '${SettingsService().currencySymbol} ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Record Payout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final amount =
        double.tryParse(amountController.text) ?? teacher.salary ?? 0;
    final result = await context.read<AccountingProvider>().recordSalaryPayout(
      teacher: teacher,
      amount: amount,
      month: month,
      paymentMethod: 'Bank Transfer',
    );

    amountController.dispose();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.message ?? (result.success ? 'Payout recorded' : 'Failed'),
        ),
        backgroundColor: result.success ? null : AppTheme.errorRed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accounting = context.watch<AccountingProvider>();
    final staff = accounting.staffWithSalary;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Manage Salary'),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              96,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ModuleHeader(
                  title: 'Salary Configuration',
                  subtitle: 'Manage base salaries and employee records',
                  showBackButton: false,
                ),
                const SizedBox(height: AppSpacing.xl),
                if (accounting.isLoading && staff.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (staff.isEmpty)
                  const EmptyState(
                    icon: Icons.people_outline,
                    title: 'No staff with salary',
                    message: 'Add salary packages in the Teachers module',
                  )
                else
                  Card(
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: staff.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final teacher = staff[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primaryBlue,
                            child: Text(
                              teacher.name.isNotEmpty
                                  ? teacher.name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(teacher.name),
                          subtitle: Text(
                            'Designation: ${teacher.designation ?? 'Staff'} · '
                            'ID: ${teacher.employeeId ?? teacher.teacherId ?? '-'}',
                          ),
                          trailing: Text(
                            SettingsService().formatCurrency(
                              teacher.salary ?? 0,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                          onTap: () => _showPayoutDialog(teacher),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            right: AppSpacing.lg,
            bottom: AppSpacing.lg,
            child: FloatingActionButton(
              onPressed: staff.isEmpty
                  ? null
                  : () {
                      if (staff.isNotEmpty) _showPayoutDialog(staff.first);
                    },
              backgroundColor: AppTheme.primaryBlue,
              tooltip: 'Record salary payout',
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
