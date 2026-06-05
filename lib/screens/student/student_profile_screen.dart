import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../providers/providers.dart';

class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final studentProvider = context.watch<StudentPortalProvider>();
    final student = studentProvider.currentStudent;
    final isMobile = ResponsiveSize.isMobile(context);

    if (student == null) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text(
                'Loading profile data...',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          children: [
            // Profile Header
            Container(
              padding: EdgeInsets.all(isMobile ? 24 : 40),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: AppTheme.primaryBlueLight,
                      child: const Icon(
                        Icons.person_rounded,
                        size: 60,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    student.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${student.className} - Section ${student.section} | Roll No: ${student.rollNumber}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Profile Information Sections
            if (!isMobile)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildPersonalInfo(context, student)),
                  const SizedBox(width: 24),
                  Expanded(child: _buildAcademicInfo(context, student)),
                ],
              )
            else
              Column(
                children: [
                  _buildPersonalInfo(context, student),
                  const SizedBox(height: 24),
                  _buildAcademicInfo(context, student),
                ],
              ),
            const SizedBox(height: 24),

            if (!isMobile)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildGuardianInfo(context, student)),
                  const SizedBox(width: 24),
                  Expanded(child: _buildAdditionalInfo(context, student)),
                ],
              )
            else
              Column(
                children: [
                  _buildGuardianInfo(context, student),
                  const SizedBox(height: 24),
                  _buildAdditionalInfo(context, student),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfo(BuildContext context, dynamic student) {
    return _ProfileSection(
      title: 'Personal Information',
      icon: Icons.person_rounded,
      gradient: const LinearGradient(
        colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
      ),
      children: [
        _InfoRow(label: 'Student Name', value: student.name),
        _InfoRow(label: 'Student ID', value: student.id),
        _InfoRow(label: 'Email', value: student.email),
        _InfoRow(label: 'Phone', value: student.phone),
        _InfoRow(label: 'Date of Birth', value: student.dateOfBirth != null ? DateFormat('MMM dd, yyyy').format(student.dateOfBirth) : 'N/A'),
        _InfoRow(label: 'Gender', value: student.gender ?? 'N/A'),
        _InfoRow(label: 'Blood Group', value: student.bloodGroup ?? 'N/A'),
      ],
    );
  }

  Widget _buildAcademicInfo(BuildContext context, dynamic student) {
    return _ProfileSection(
      title: 'Academic Information',
      icon: Icons.school_rounded,
      gradient: const LinearGradient(
        colors: [Color(0xFF43e97b), Color(0xFF38f9d7)],
      ),
      children: [
        _InfoRow(label: 'Class', value: student.className),
        _InfoRow(label: 'Section', value: student.section),
        _InfoRow(label: 'Roll Number', value: student.rollNumber),
        _InfoRow(label: 'Admission Date', value: DateFormat('MMM dd, yyyy').format(student.admissionDate)),
        _InfoRow(label: 'Attendance %', value: '${student.attendancePercentage.toStringAsFixed(1)}%'),
        _InfoRow(label: 'GPA', value: student.gpa.toStringAsFixed(2)),
      ],
    );
  }

  Widget _buildGuardianInfo(BuildContext context, dynamic student) {
    return _ProfileSection(
      title: 'Guardian Information',
      icon: Icons.family_restroom_rounded,
      gradient: const LinearGradient(
        colors: [Color(0xFFf093fb), Color(0xFFf5576c)],
      ),
      children: [
        _InfoRow(label: 'Guardian Name', value: student.guardianName ?? 'N/A'),
        _InfoRow(label: 'Guardian Contact', value: student.guardianContact ?? 'N/A'),
        _InfoRow(label: 'Guardian Email', value: student.guardianEmail ?? 'N/A'),
        _InfoRow(label: 'Parent Name', value: student.parentName ?? 'N/A'),
        _InfoRow(label: 'Parent Phone', value: student.parentPhone ?? 'N/A'),
      ],
    );
  }

  Widget _buildAdditionalInfo(BuildContext context, dynamic student) {
    return _ProfileSection(
      title: 'Additional Information',
      icon: Icons.info_rounded,
      gradient: const LinearGradient(
        colors: [Color(0xFF667eea), Color(0xFF764ba2)],
      ),
      children: [
        _InfoRow(label: 'Address', value: student.address ?? 'N/A'),
        _InfoRow(label: 'Emergency Contact', value: student.emergencyContact ?? 'N/A'),
        _InfoRow(label: 'Fee Status', value: student.feeStatus),
      ],
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Gradient gradient;
  final List<Widget> children;

  const _ProfileSection({
    required this.title,
    required this.icon,
    required this.gradient,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 32),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Text(
            ':',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
