import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class AddAttendanceScreen extends StatefulWidget {
  const AddAttendanceScreen({super.key});

  @override
  State<AddAttendanceScreen> createState() => _AddAttendanceScreenState();
}

class _AddAttendanceScreenState extends State<AddAttendanceScreen> {
  final List<Map<String, dynamic>> _students = [
    {
      'rollNo': 'ADM202605222617',
      'name': 'Asad Khan',
      'status': 'Absent',
      'remarks': ''
    },
    {
      'rollNo': 'ADM202605228767',
      'name': 'Usman Ali',
      'status': 'Present',
      'remarks': ''
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Mark Attendance',
              subtitle: 'Play Group / Section A',
              showBackButton: true,
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildAttendanceTable(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Mark Attendance - Play Group / A',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Serif',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 30,
                  height: 3,
                  decoration: BoxDecoration(
                    color: Colors.blueAccent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Date: ${DateTimeHelper.formatDate(DateTime.now())}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceTable(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isMobile)
              ..._students.map((student) => _buildStudentCard(student))
            else ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text('ROLL NO',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.mediumGray)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('STUDENT NAME',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.mediumGray)),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text('STATUS',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.mediumGray)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('REMARKS',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.mediumGray)),
                    ),
                  ],
                ),
              ),
              const Divider(),
              ..._students.map((student) => _buildStudentRow(student)),
            ],
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: isMobile ? double.infinity : null,
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Attendance submitted successfully')),
                      );
                      context.pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Submit Attendance'),
                  ),
                ),
                SizedBox(
                  width: isMobile ? double.infinity : null,
                  child: OutlinedButton(
                    onPressed: () => context.pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2563EB),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Back to Dashboard'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentCard(Map<String, dynamic> student) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                student['name'],
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                'Roll: ${student['rollNo'].toString().substring(student['rollNo'].length - 4)}',
                style: const TextStyle(fontSize: 12, color: AppTheme.mediumGray),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('STATUS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.mediumGray)),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildRadioButton(student, 'Present'),
              const SizedBox(width: 24),
              _buildRadioButton(student, 'Absent'),
            ],
          ),
          const SizedBox(height: 16),
          const Text('REMARKS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.mediumGray)),
          const SizedBox(height: 8),
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE2E8F0)),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentRow(Map<String, dynamic> student) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(student['rollNo'],
                style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B))),
          ),
          Expanded(
            flex: 2,
            child: Text(student['name'],
                style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B))),
          ),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                _buildRadioButton(student, 'Present'),
                const SizedBox(width: 16),
                _buildRadioButton(student, 'Absent'),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE2E8F0)),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioButton(Map<String, dynamic> student, String value) {
    bool isSelected = student['status'] == value;
    return InkWell(
      onTap: () {
        setState(() {
          student['status'] = value;
        });
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? const Color(0xFF0F766E) : const Color(0xFFCBD5E1),
                width: 2,
              ),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF0F766E),
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Text(value, style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B))),
        ],
      ),
    );
  }
}
