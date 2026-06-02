import 'package:flutter/material.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Form Controllers
  final _nameController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _motherNameController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _phoneController = TextEditingController();
  final _parentContactController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _previousSchoolController = TextEditingController();
  final _nationalityController = TextEditingController();
  final _feeDetailsController = TextEditingController();
  final _transportDetailsController = TextEditingController();
  final _passwordController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedGender;
  String? _selectedClass;
  String? _selectedSection;
  String? _selectedBloodGroup;
  String? _selectedReligion;
  DateTime? _selectedDob;
  DateTime? _selectedAdmissionDate;
  String _status = 'Active';

  final List<String> _classes = [
    '1st',
    '2nd',
    '3rd',
    '4th',
    '5th',
    '6th',
    '7th',
    '8th',
    '9th',
    '10th',
  ];
  final List<String> _sections = ['A', 'B', 'C', 'D'];
  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];
  final List<String> _religions = [
    'Islam',
    'Christianity',
    'Hinduism',
    'Sikhism',
    'Other',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _fatherNameController.dispose();
    _motherNameController.dispose();
    _studentIdController.dispose();
    _phoneController.dispose();
    _parentContactController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _previousSchoolController.dispose();
    _nationalityController.dispose();
    _feeDetailsController.dispose();
    _transportDetailsController.dispose();
    _passwordController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Student admission successful!'),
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
        ? const LoadingWidget(message: 'Processing admission...')
        : SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ModuleHeader(
                    title: 'Student Admission',
                    subtitle: 'Register a new student to the institution',
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader('Basic Information'),
                          const SizedBox(height: AppSpacing.md),
                          _buildResponsiveGrid([
                            CustomTextField(
                              label: 'Full Name',
                              controller: _nameController,
                              prefixIcon: Icons.person_outline,
                              required: true,
                              validator: (v) =>
                                  v?.isEmpty ?? true ? 'Required' : null,
                            ),
                            CustomTextField(
                              label: 'Student ID / Roll No',
                              controller: _studentIdController,
                              prefixIcon: Icons.numbers_outlined,
                              required: true,
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.md),
                          _buildResponsiveGrid([
                            CustomTextField(
                              label: 'Father Name',
                              controller: _fatherNameController,
                              prefixIcon: Icons.person_pin_outlined,
                              required: true,
                            ),
                            CustomTextField(
                              label: 'Mother Name',
                              controller: _motherNameController,
                              prefixIcon: Icons.person_pin_outlined,
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.md),
                          _buildResponsiveGrid([
                            CustomDropdown<String>(
                              label: 'Gender',
                              value: _selectedGender,
                              items: const ['Male', 'Female', 'Other'],
                              itemLabelBuilder: (v) => v,
                              onChanged: (v) =>
                                  setState(() => _selectedGender = v),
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
                          _buildSectionHeader('Academic Details'),
                          const SizedBox(height: AppSpacing.md),
                          _buildResponsiveGrid([
                            CustomDropdown<String>(
                              label: 'Class',
                              value: _selectedClass,
                              items: _classes,
                              itemLabelBuilder: (v) => v,
                              onChanged: (v) =>
                                  setState(() => _selectedClass = v),
                              required: true,
                            ),
                            CustomDropdown<String>(
                              label: 'Section',
                              value: _selectedSection,
                              items: _sections,
                              itemLabelBuilder: (v) => v,
                              onChanged: (v) =>
                                  setState(() => _selectedSection = v),
                              required: true,
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.md),
                          _buildResponsiveGrid([
                            _buildDatePicker(
                              label: 'Admission Date',
                              selectedDate: _selectedAdmissionDate,
                              onDateSelected: (date) =>
                                  setState(() => _selectedAdmissionDate = date),
                            ),
                            CustomTextField(
                              label: 'Previous School',
                              controller: _previousSchoolController,
                              prefixIcon: Icons.account_balance_outlined,
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.xl),
                          _buildSectionHeader('Contact & Logistics'),
                          const SizedBox(height: AppSpacing.md),
                          _buildResponsiveGrid([
                            CustomTextField(
                              label: 'Phone Number',
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              prefixIcon: Icons.phone_outlined,
                            ),
                            CustomTextField(
                              label: 'Parent Contact',
                              controller: _parentContactController,
                              keyboardType: TextInputType.phone,
                              prefixIcon: Icons.contact_phone_outlined,
                              required: true,
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.md),
                          _buildResponsiveGrid([
                            CustomTextField(
                              label: 'Email',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: Icons.email_outlined,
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
                          _buildSectionHeader('Other Details'),
                          const SizedBox(height: AppSpacing.md),
                          _buildResponsiveGrid([
                            CustomDropdown<String>(
                              label: 'Blood Group',
                              value: _selectedBloodGroup,
                              items: _bloodGroups,
                              itemLabelBuilder: (v) => v,
                              onChanged: (v) =>
                                  setState(() => _selectedBloodGroup = v),
                            ),
                            CustomDropdown<String>(
                              label: 'Religion',
                              value: _selectedReligion,
                              items: _religions,
                              itemLabelBuilder: (v) => v,
                              onChanged: (v) =>
                                  setState(() => _selectedReligion = v),
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.md),
                          _buildResponsiveGrid([
                            CustomTextField(
                              label: 'Nationality',
                              controller: _nationalityController,
                              prefixIcon: Icons.flag_outlined,
                            ),
                            CustomDropdown<String>(
                              label: 'Status',
                              value: _status,
                              items: const ['Active', 'Inactive', 'Suspended'],
                              itemLabelBuilder: (v) => v,
                              onChanged: (v) => setState(() => _status = v!),
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.xl),
                          _buildSectionHeader('Fees & Transport'),
                          const SizedBox(height: AppSpacing.md),
                          _buildResponsiveGrid([
                            CustomTextField(
                              label: 'Fee Details (Monthly)',
                              controller: _feeDetailsController,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.payments_outlined,
                            ),
                            CustomTextField(
                              label: 'Transport Route/Details',
                              controller: _transportDetailsController,
                              prefixIcon: Icons.directions_bus_outlined,
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.xl),
                          _buildSectionHeader('Security'),
                          const SizedBox(height: AppSpacing.md),
                          CustomTextField(
                            label: 'Account Password',
                            controller: _passwordController,
                            obscureText: true,
                            prefixIcon: Icons.lock_outline,
                            required: true,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          CustomTextField(
                            label: 'Notes / Remarks',
                            controller: _notesController,
                            prefixIcon: Icons.note_outlined,
                            maxLines: 3,
                          ),
                        ],
                      ),
                    ),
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
            label: 'Submit Admission',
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
                side: const BorderSide(color: AppTheme.border),
              ),
              child: const Text('Cancel'),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        const Spacer(),
        SizedBox(
          width: 150,
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              side: const BorderSide(color: AppTheme.border),
            ),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        PrimaryButton(
          label: 'Submit Admission',
          onPressed: _submitForm,
          width: 200,
          height: 50,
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
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppTheme.secondaryGray,
            fontWeight: FontWeight.w500,
          ),
        ),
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.white,
              border: Border.all(color: AppTheme.border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: AppTheme.secondaryGray,
                ),
                const SizedBox(width: 10),
                Text(
                  selectedDate == null
                      ? 'Select Date'
                      : DateTimeHelper.formatDate(selectedDate),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: selectedDate == null
                        ? Colors.grey
                        : AppTheme.textDark,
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
