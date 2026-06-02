import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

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
              child: TextFormField(
                controller: _studentSearchController,
                decoration: const InputDecoration(
                  labelText: 'Student Name or Roll No',
                  prefixIcon: Icon(Icons.person_search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            SizedBox(
              width: isMobile ? double.infinity : 200,
              child: DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Exam',
                  border: OutlineInputBorder(),
                ),
                items: ['Final Term 2024', 'Mid Term 2024']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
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
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Container(
          width: 800, // Fixed width for DMC preview to maintain layout
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              _buildDmcHeader(),
              const Divider(height: 40, thickness: 2),
              _buildStudentInfo(),
              const SizedBox(height: AppSpacing.lg),
              _buildMarksGrid(),
              const SizedBox(height: AppSpacing.xl),
              _buildDmcFooter(),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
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
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDmcHeader() {
    return Column(
      children: [
        const Text(
          'EXAMINATION DEPARTMENT',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const Text(
          'DETAILED MARKS CERTIFICATE',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        const Text(
          'ACADEMIC SESSION 2023-2024',
          style: TextStyle(fontSize: 16),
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
            Text(l1, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Text(v1),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(l2, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Text(v2),
          ],
        ),
      ],
    );
  }

  Widget _buildMarksGrid() {
    return Table(
      border: TableBorder.all(color: Colors.grey.shade300),
      children: [
        const TableRow(
          decoration: BoxDecoration(color: Colors.blue),
          children: [
            Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'Subject',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'Total Marks',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'Obtained',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'Grade',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        _buildMarksRow('Mathematics', '100', '85', 'A'),
        _buildMarksRow('Physics', '100', '78', 'B'),
        _buildMarksRow('Chemistry', '100', '92', 'A+'),
        _buildMarksRow('English', '100', '80', 'A'),
      ],
    );
  }

  TableRow _buildMarksRow(String sub, String total, String obt, String grade) {
    return TableRow(
      children: [
        Padding(padding: const EdgeInsets.all(8), child: Text(sub)),
        Padding(padding: const EdgeInsets.all(8), child: Text(total)),
        Padding(padding: const EdgeInsets.all(8), child: Text(obt)),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            grade,
            style: const TextStyle(fontWeight: FontWeight.bold),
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
            const Text('Total: 335/400'),
            const Text('Percentage: 83.7%'),
          ],
        ),
        const Column(
          children: [
            SizedBox(
              height: 40,
              width: 120,
              child: Divider(color: Colors.black),
            ),
            Text('Principal Signature'),
          ],
        ),
      ],
    );
  }
}
