import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_colors.dart';

class ResultSummaryScreen extends StatefulWidget {
  const ResultSummaryScreen({super.key});

  @override
  State<ResultSummaryScreen> createState() => _ResultSummaryScreenState();
}

class _ResultSummaryScreenState extends State<ResultSummaryScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Result Summary',
            subtitle: 'Overview and analytics of examination performance',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildSummaryStats(),
          const SizedBox(height: AppSpacing.xl),
          _buildClassWisePerformance(),
        ],
      ),
    );
  }

  Widget _buildSummaryStats() {
    final bool isMobile = ResponsiveSize.isMobile(context);

    if (isMobile) {
      return Column(
        children: [
          const Row(
            children: [
              Expanded(
                child: InfoCard(
                  label: 'Total Students',
                  value: '450',
                  icon: Icons.people,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoCard(
                  label: 'Passed',
                  value: '412',
                  icon: Icons.check_circle,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Row(
            children: [
              Expanded(
                child: InfoCard(
                  label: 'Failed',
                  value: '38',
                  icon: Icons.cancel,
                  color: AppColors.error,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoCard(
                  label: 'Pass %',
                  value: '91.5%',
                  icon: Icons.trending_up,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return const Row(
      children: [
        Expanded(
          child: InfoCard(
            label: 'Total Students',
            value: '450',
            icon: Icons.people,
            color: AppColors.primary,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: InfoCard(
            label: 'Passed',
            value: '412',
            icon: Icons.check_circle,
            color: AppColors.success,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: InfoCard(
            label: 'Failed',
            value: '38',
            icon: Icons.cancel,
            color: AppColors.error,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: InfoCard(
            label: 'Pass %',
            value: '91.5%',
            icon: Icons.trending_up,
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }

  Widget _buildClassWisePerformance() {
    final bool isMobile = ResponsiveSize.isMobile(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Class-wise Pass/Fail Analysis',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (isMobile)
            _buildMobileListView()
          else
            _buildDesktopTable(),
        ],
      ),
    );
  }

  Widget _buildDesktopTable() {
    return Column(
      children: [
        const DataTableHeader(
          columns: [
            'Class',
            'Total Students',
            'Passed',
            'Failed',
            'Pass %',
          ],
          columnWidths: [150, 150, 150, 150, 150],
        ),
        const DataTableRow(
          values: ['10th', '80', '78', '2', '97.5%'],
          columnWidths: [150, 150, 150, 150, 150],
        ),
        const DataTableRow(
          isEven: true,
          values: ['9th', '85', '80', '5', '94.1%'],
          columnWidths: [150, 150, 150, 150, 150],
        ),
        const DataTableRow(
          values: ['8th', '90', '82', '8', '91.1%'],
          columnWidths: [150, 150, 150, 150, 150],
        ),
      ],
    );
  }

  Widget _buildMobileListView() {
    final data = [
      ['10th', '80', '78', '2', '97.5%'],
      ['9th', '85', '80', '5', '94.1%'],
      ['8th', '90', '82', '8', '91.1%'],
    ];

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: data.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final row = data[index];
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Class ${row[0]}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      row[4], // Pass %
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatItem('Total', row[1]),
                  _buildStatItem('Passed', row[2], color: AppColors.success),
                  _buildStatItem('Failed', row[3], color: AppColors.error),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

