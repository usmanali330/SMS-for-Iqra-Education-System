import 'package:flutter/material.dart';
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
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ModuleHeader(
                title: 'Salary Configuration',
                subtitle: 'Manage base salaries and employee records',
              ),
              const SizedBox(height: AppSpacing.xl),
              Card(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 5,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppTheme.primaryBlue,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      title: const Text('Employee Name'),
                      subtitle: const Text('Designation: Teacher'),
                      trailing: const Text(
                        '₹25,000',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      onTap: () {},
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
            onPressed: () {},
            backgroundColor: AppTheme.primaryBlue,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
