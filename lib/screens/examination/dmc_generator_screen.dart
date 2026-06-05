import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_colors.dart';

class DmcGeneratorScreen extends StatefulWidget {
  const DmcGeneratorScreen({super.key});

  @override
  State<DmcGeneratorScreen> createState() => _DmcGeneratorScreenState();
}

class _DmcGeneratorScreenState extends State<DmcGeneratorScreen> {
  final TextEditingController _studentSearchController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'DMC Generator',
            subtitle: 'Generate student result cards and DMCs',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildSearchSection(),
          const SizedBox(height: AppSpacing.lg),
          _buildPreviewSection(),
        ],
      ),
    );
  }

  Widget _buildSearchSection() {
    final bool isMobile = ResponsiveSize.isMobile(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: isMobile ? double.infinity : 300,
              child: CustomTextField(
                controller: _studentSearchController,
                label: 'Student Name or Roll No',
                prefixIcon: Icons.person_search,
              ),
            ),
            SizedBox(
              width: isMobile ? double.infinity : 200,
              child: CustomDropdown<String>(
                label: 'Exam',
                value: 'Final Term 2024',
                items: const ['Final Term 2024', 'Mid Term 2024'],
                itemLabelBuilder: (v) => v,
                onChanged: (v) {},
              ),
            ),
            PrimaryButton(
              label: 'Search',
              onPressed: () {},
              icon: Icons.search,
              width: isMobile ? double.infinity : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewSection() {
    final bool isMobile = ResponsiveSize.isMobile(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              width: isMobile ? 600 : 800, // Adjusted for mobile preview but still maintainable
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  _buildDmcHeader(),
                  const Divider(height: 40, thickness: 2, color: AppColors.border),
                  _buildStudentInfo(),
                  const SizedBox(height: AppSpacing.lg),
                  _buildMarksGrid(),
                  const SizedBox(height: AppSpacing.xl),
                  _buildDmcFooter(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              alignment: WrapAlignment.center,
              children: [
                PrimaryButton(
                  label: 'Print DMC',
                  onPressed: () {},
                  icon: Icons.print,
                  width: isMobile ? double.infinity : null,
                ),
                SizedBox(
                  width: isMobile ? double.infinity : null,
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download),
                    label: const Text('Save PDF'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDmcHeader() {
    return Column(
      children: [
        Text(
          'EXAMINATION DEPARTMENT',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            letterSpacing: 2,
            fontWeight: FontWeight.w800,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'DETAILED MARKS CERTIFICATE',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'ACADEMIC SESSION 2023-2024',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildStudentInfo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildInfoColumn(
          'Student Name:',
          'John Doe',
          'Father Name:',
          'Mr. Smith',
        ),
        _buildInfoColumn(
          'Roll Number:',
          '2024-1001',
          'Class:',
          '10th (Section A)',
        ),
      ],
    );
  }

  Widget _buildInfoColumn(String l1, String v1, String l2, String v2) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l1,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              v1,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              l2,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              v2,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMarksGrid() {
    return Table(
      border: TableBorder.all(color: AppColors.border, width: 1.5),
      children: [
        TableRow(
          decoration: const BoxDecoration(color: AppColors.primaryLight),
          children: [
            _buildTableHeaderCell('Subject'),
            _buildTableHeaderCell('Total Marks'),
            _buildTableHeaderCell('Obtained'),
            _buildTableHeaderCell('Grade'),
          ],
        ),
        _buildMarksRow('Mathematics', '100', '85', 'A'),
        _buildMarksRow('Physics', '100', '78', 'B'),
        _buildMarksRow('Chemistry', '100', '92', 'A+'),
        _buildMarksRow('English', '100', '80', 'A'),
      ],
    );
  }

  Widget _buildTableHeaderCell(String text) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
    );
  }

  TableRow _buildMarksRow(String sub, String total, String obt, String grade) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            sub,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(total),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            obt,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.successLight,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              grade,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDmcFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total: 335/400',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Percentage: 83.7%',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        Column(
          children: [
            const SizedBox(
              height: 40,
              width: 150,
              child: Divider(color: AppColors.tertiary, thickness: 1),
            ),
            Text(
              'Principal Signature',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

