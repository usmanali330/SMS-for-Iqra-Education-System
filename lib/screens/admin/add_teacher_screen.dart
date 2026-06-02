import 'package:flutter/material.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class AddTeacherScreen extends StatefulWidget {
  const AddTeacherScreen({super.key});

  @override
  State<AddTeacherScreen> createState() => _AddTeacherScreenState();
}

class _AddTeacherScreenState extends State<AddTeacherScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Form Controllers
  final _nameController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _cnicController = TextEditingController();
  final _teacherIdController = TextEditingController();
  final _qualificationController = TextEditingController();
  final _experienceController = TextEditingController();
  final _specializationController = TextEditingController();
  final _salaryController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _notesController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _selectedGender;
  DateTime? _selectedDob;
  DateTime? _selectedJoiningDate;
  String _status = 'Active';

  @override
  void dispose() {
    _nameController.dispose();
    _fatherNameController.dispose();
    _cnicController.dispose();
    _teacherIdController.dispose();
    _qualificationController.dispose();
    _experienceController.dispose();
    _specializationController.dispose();
    _salaryController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _emergencyContactController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _notesController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Teacher registered successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const LoadingWidget(message: 'Registering teacher...')
        : SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ModuleHeader(
                    title: 'Add Teacher',
                    subtitle: 'Register a new faculty member to the system',
                    showBackButton: true,
                    onBackTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _buildSectionHeader('Personal Information'),
                  const SizedBox(height: AppSpacing.md),
                  _buildResponsiveGrid([
                    CustomTextField(
                      label: 'Full Name',
                      controller: _nameController,
                      prefixIcon: Icons.person_outline,
                      required: true,
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    CustomTextField(
                      label: 'Father Name',
                      controller: _fatherNameController,
                      prefixIcon: Icons.person_pin_outlined,
                      required: true,
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.md),
                  _buildResponsiveGrid([
                    CustomTextField(
                      label: 'CNIC / ID Card',
                      controller: _cnicController,
                      prefixIcon: Icons.badge_outlined,
                      required: true,
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    CustomTextField(
                      label: 'Teacher ID',
                      controller: _teacherIdController,
                      prefixIcon: Icons.numbers_outlined,
                      required: true,
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.md),
                  _buildResponsiveGrid([
                    CustomDropdown<String>(
                      label: 'Gender',
                      value: _selectedGender,
                      items: const ['Male', 'Female', 'Other'],
                      itemLabelBuilder: (v) => v,
                      onChanged: (v) => setState(() => _selectedGender = v),
                      required: true,
                    ),
                    _buildDatePicker(
                      label: 'Date of Birth',
                      selectedDate: _selectedDob,
                      onDateSelected: (date) =>
                          setState(() => _selectedDob = date),
                    ),
                  ]),

                  const SizedBox(height: AppSpacing.xl),
                  _buildSectionHeader('Professional Details'),
                  const SizedBox(height: AppSpacing.md),
                  _buildResponsiveGrid([
                    CustomTextField(
                      label: 'Qualification',
                      controller: _qualificationController,
                      prefixIcon: Icons.school_outlined,
                      required: true,
                    ),
                    CustomTextField(
                      label: 'Experience (Years)',
                      controller: _experienceController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.work_history_outlined,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.md),
                  _buildResponsiveGrid([
                    CustomTextField(
                      label: 'Subject Specialization',
                      controller: _specializationController,
                      prefixIcon: Icons.subject_outlined,
                      required: true,
                    ),
                    CustomTextField(
                      label: 'Salary',
                      controller: _salaryController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.currency_rupee_outlined,
                      required: true,
                    ),
                  ]),

                  const SizedBox(height: AppSpacing.xl),
                  _buildSectionHeader('Contact Information'),
                  const SizedBox(height: AppSpacing.md),
                  _buildResponsiveGrid([
                    CustomTextField(
                      label: 'Email Address',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.email_outlined,
                      validator: (v) => (v != null && !v.isValidEmail())
                          ? 'Invalid email'
                          : null,
                    ),
                    CustomTextField(
                      label: 'Phone Number',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.phone_outlined,
                      required: true,
                      validator: (v) => (v != null && !v.isValidPhone())
                          ? 'Invalid phone'
                          : null,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.md),
                  _buildResponsiveGrid([
                    CustomTextField(
                      label: 'Emergency Contact',
                      controller: _emergencyContactController,
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.contact_phone_outlined,
                    ),
                    CustomTextField(
                      label: 'City',
                      controller: _cityController,
                      prefixIcon: Icons.location_city_outlined,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    label: 'Complete Address',
                    controller: _addressController,
                    prefixIcon: Icons.home_outlined,
                    maxLines: 2,
                  ),

                  const SizedBox(height: AppSpacing.xl),
                  _buildSectionHeader('Account & System'),
                  const SizedBox(height: AppSpacing.md),
                  _buildResponsiveGrid([
                    _buildDatePicker(
                      label: 'Joining Date',
                      selectedDate: _selectedJoiningDate,
                      onDateSelected: (date) =>
                          setState(() => _selectedJoiningDate = date),
                    ),
                    CustomDropdown<String>(
                      label: 'Status',
                      value: _status,
                      items: const ['Active', 'Inactive', 'On Leave'],
                      itemLabelBuilder: (v) => v,
                      onChanged: (v) => setState(() => _status = v!),
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.md),
                  _buildResponsiveGrid([
                    CustomTextField(
                      label: 'Password',
                      controller: _passwordController,
                      obscureText: true,
                      prefixIcon: Icons.lock_outline,
                      required: true,
                    ),
                    CustomTextField(
                      label: 'Confirm Password',
                      controller: _confirmPasswordController,
                      obscureText: true,
                      prefixIcon: Icons.lock_reset_outlined,
                      required: true,
                      validator: (v) => v != _passwordController.text
                          ? 'Passwords do not match'
                          : null,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    label: 'Notes',
                    controller: _notesController,
                    prefixIcon: Icons.note_outlined,
                    maxLines: 3,
                  ),

                  const SizedBox(height: AppSpacing.xxl),
                  _buildFormActions(),
                  const SizedBox(height: AppSpacing.xxxl),
                ],
              ),
            ),
          );
  }

  Widget _buildFormActions() {
    final isMobile = ResponsiveSize.isMobile(context);
    if (isMobile) {
      return Column(
        children: [
          PrimaryButton(
            label: 'Register Teacher',
            onPressed: _submitForm,
            width: double.infinity,
            height: 50,
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: const Text('Cancel'),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: PrimaryButton(
            label: 'Register Teacher',
            onPressed: _submitForm,
            height: 50,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryBlue,
          ),
        ),
        const Divider(),
      ],
    );
  }

  Widget _buildResponsiveGrid(List<Widget> children) {
    final isMobile = ResponsiveSize.isMobile(context);
    if (isMobile) {
      return Column(
        children: children
            .map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: c,
              ),
            )
            .toList(),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children
          .map(
            (c) => Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: c,
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime? selectedDate,
    required Function(DateTime) onDateSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: DateTime(1950),
              lastDate: DateTime(2100),
            );
            if (date != null) onDateSelected(date);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.mediumGray),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 20,
                  color: AppTheme.secondaryGray,
                ),
                const SizedBox(width: 10),
                Text(
                  selectedDate == null
                      ? 'Select Date'
                      : DateTimeHelper.formatDate(selectedDate),
                  style: TextStyle(
                    color: selectedDate == null ? Colors.grey : Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
