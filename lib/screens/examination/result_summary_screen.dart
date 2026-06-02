import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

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
                  color: AppTheme.primaryBlue,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoCard(
                  label: 'Passed',
                  value: '412',
                  icon: Icons.check_circle,
                  color: AppTheme.successGreen,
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
                  color: AppTheme.errorRed,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoCard(
                  label: 'Pass %',
                  value: '91.5%',
                  icon: Icons.trending_up,
                  color: AppTheme.warningOrange,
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
            color: AppTheme.primaryBlue,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: InfoCard(
            label: 'Passed',
            value: '412',
            icon: Icons.check_circle,
            color: AppTheme.successGreen,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: InfoCard(
            label: 'Failed',
            value: '38',
            icon: Icons.cancel,
            color: AppTheme.errorRed,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: InfoCard(
            label: 'Pass %',
            value: '91.5%',
            icon: Icons.trending_up,
            color: AppTheme.warningOrange,
          ),
        ),
      ],
    );
  }

  Widget _buildClassWisePerformance() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: MediaQuery.of(context).size.width - 48,
              ),
              child: Column(
                children: [
                  DataTableHeader(
                    columns: const [
                      'Class',
                      'Total Students',
                      'Passed',
                      'Failed',
                      'Pass %',
                    ],
                    columnWidths: const [150, 150, 150, 150, 150],
                  ),
                  DataTableRow(
                    values: const ['10th', '80', '78', '2', '97.5%'],
                    columnWidths: const [150, 150, 150, 150, 150],
                  ),
                  DataTableRow(
                    isEven: true,
                    values: const ['9th', '85', '80', '5', '94.1%'],
                    columnWidths: const [150, 150, 150, 150, 150],
                  ),
                  DataTableRow(
                    values: const ['8th', '90', '82', '8', '91.1%'],
                    columnWidths: const [150, 150, 150, 150, 150],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
