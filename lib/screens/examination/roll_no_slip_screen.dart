import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class RollNoSlipScreen extends StatefulWidget {
  const RollNoSlipScreen({super.key});

  @override
  State<RollNoSlipScreen> createState() => _RollNoSlipScreenState();
}

class _RollNoSlipScreenState extends State<RollNoSlipScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Roll No Slips',
            subtitle: 'Generate and print examination entry slips',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildFilters(),
          const SizedBox(height: AppSpacing.lg),
          _buildSlipsPreview(),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: PrimaryButton(
              label: 'Download All (PDF)',
              onPressed: () {},
              icon: Icons.download,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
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
              width: isMobile ? double.infinity : 200,
              child: _buildDropdown('Exam', ['Final Term 2024']),
            ),
            SizedBox(
              width: isMobile ? double.infinity : 150,
              child: _buildDropdown('Class', ['10th', '9th']),
            ),
            PrimaryButton(
              label: 'Generate Slips',
              onPressed: () {},
              width: isMobile ? double.infinity : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) {},
      initialValue: items.first,
    );
  }

  Widget _buildSlipsPreview() {
    return Center(
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.lg,
        alignment: WrapAlignment.center,
        children: [
          _buildSingleSlip('John Doe', '1001', '10th-A'),
          _buildSingleSlip('Jane Smith', '1002', '10th-A'),
        ],
      ),
    );
  }

  Widget _buildSingleSlip(String name, String roll, String cls) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 1.5),
        color: Colors.white,
      ),
      child: Column(
        children: [
          const Text(
            'SCHOOL MANAGEMENT SYSTEM',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const Text(
            'ROLL NUMBER SLIP - FINAL TERM 2024',
            style: TextStyle(fontSize: 12, color: Colors.black),
            textAlign: TextAlign.center,
          ),
          const Divider(thickness: 1.5, color: Colors.black),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 80,
                height: 100,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  color: Colors.grey.shade100,
                ),
                child: const Center(
                  child: Text(
                    'Photo',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Name: $name',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      'Roll No: $roll',
                      style: const TextStyle(color: Colors.black),
                    ),
                    Text(
                      'Class: $cls',
                      style: const TextStyle(color: Colors.black),
                    ),
                    const Text(
                      'Center: Main Hall',
                      style: TextStyle(color: Colors.black),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.qr_code, size: 60, color: Colors.black),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Note: Candidates must bring this slip to the examination hall.',
            style: TextStyle(
              fontSize: 9,
              fontStyle: FontStyle.italic,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
