import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/student_model.dart';
import '../../providers/student_provider.dart';
import '../../repositories/parent_repository.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class StudentFormScreen extends StatefulWidget {
  final int? studentId;

  const StudentFormScreen({super.key, this.studentId});

  bool get isEdit => studentId != null;

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _parentRepository = ParentRepository();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _admissionNoController = TextEditingController();
  final _rollNoController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _motherNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _parentPhoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  String? _gender;
  String? _bloodGroup;
  String? _feeStatus;
  int? _selectedClassId;
  int _status = 1;
  DateTime? _dob;
  DateTime? _admissionDate;
  bool _isLoading = false;
  bool _isInitializing = true;
  StudentModel? _existing;

  final _genders = ['Male', 'Female'];
  final _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final _feeStatuses = ['Paid', 'Unpaid', 'Pending', 'Partial'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final provider = context.read<StudentProvider>();
    if (provider.classes.isEmpty) {
      await provider.fetchStudents();
    }

    if (widget.isEdit) {
      final student = await provider.getStudentById(widget.studentId!);
      if (student != null && mounted) {
        _existing = student;
        _firstNameController.text = student.firstName;
        _lastNameController.text = student.lastName ?? '';
        _studentIdController.text = student.studentId ?? '';
        _admissionNoController.text = student.admissionNo ?? '';
        _rollNoController.text = student.rollNo ?? '';
        _fatherNameController.text = student.fatherName ?? '';
        _motherNameController.text = student.motherName ?? '';
        _phoneController.text = student.phone ?? '';
        _emailController.text = student.email ?? '';
        _addressController.text = student.address ?? '';
        _gender = student.gender;
        _bloodGroup = student.bloodGroup;
        _feeStatus = student.feeStatus;
        _selectedClassId = student.classId;
        _status = student.status;
        if (student.dateOfBirth != null) {
          _dob = DateTime.tryParse(student.dateOfBirth!);
        }
        if (student.admissionDate != null) {
          _admissionDate = DateTime.tryParse(student.admissionDate!);
        }
        if (student.parentId != null) {
          final parent = await _parentRepository.getParentById(student.parentId!);
          if (parent?.phone != null) {
            _parentPhoneController.text = parent!.phone!;
          }
        }
      }
    } else {
      _admissionDate = DateTime.now();
      _feeStatus = 'Unpaid';
      _gender = 'Male';
    }

    if (mounted) {
      setState(() => _isInitializing = false);
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _studentIdController.dispose();
    _admissionNoController.dispose();
    _rollNoController.dispose();
    _fatherNameController.dispose();
    _motherNameController.dispose();
    _phoneController.dispose();
    _parentPhoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClassId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a class')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final now = DateTime.now().toIso8601String();
    final student = StudentModel(
      id: _existing?.id,
      studentId: _studentIdController.text.trim().isEmpty
          ? 'STD-${DateTime.now().millisecondsSinceEpoch}'
          : _studentIdController.text.trim(),
      admissionNo: _admissionNoController.text.trim().isEmpty
          ? 'ADM-${DateTime.now().millisecondsSinceEpoch}'
          : _admissionNoController.text.trim(),
      rollNo: _rollNoController.text.trim(),
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      fatherName: _fatherNameController.text.trim(),
      motherName: _motherNameController.text.trim(),
      gender: _gender,
      dateOfBirth: _dob?.toIso8601String().split('T').first,
      bloodGroup: _bloodGroup,
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      address: _addressController.text.trim(),
      classId: _selectedClassId,
      parentId: _existing?.parentId,
      admissionDate: _admissionDate?.toIso8601String().split('T').first,
      feeStatus: _feeStatus,
      status: _status,
      createdAt: _existing?.createdAt ?? now,
    );

    final provider = context.read<StudentProvider>();
    final success = await provider.saveStudent(
      student: student,
      parentPhone: _parentPhoneController.text.trim(),
      isEdit: widget.isEdit,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? widget.isEdit
                  ? 'Student updated successfully'
                  : 'Student added successfully'
              : provider.errorMessage ?? 'Save failed',
        ),
        backgroundColor: success ? Colors.green : null,
      ),
    );

    if (success) {
      context.go('/students');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing || _isLoading) {
      return const LoadingWidget();
    }

    final provider = context.watch<StudentProvider>();
    final classItems = provider.classes;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: widget.isEdit ? 'Edit Student' : 'Add Student',
              subtitle: widget.isEdit
                  ? 'Update student record'
                  : 'Register a new student',
            ),
            const SizedBox(height: AppSpacing.xl),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _section('Personal Information'),
                    AdaptiveFormGrid(
                      children: [
                        CustomTextField(
                          label: 'First Name',
                          controller: _firstNameController,
                          prefixIcon: Icons.person_outline,
                          required: true,
                          validator: (v) =>
                              v?.trim().isEmpty ?? true ? 'Required' : null,
                        ),
                        CustomTextField(
                          label: 'Last Name',
                          controller: _lastNameController,
                          prefixIcon: Icons.person_outline,
                        ),
                        CustomTextField(
                          label: 'Student ID',
                          controller: _studentIdController,
                          prefixIcon: Icons.badge_outlined,
                          hint: 'Auto-generated if empty',
                        ),
                        CustomTextField(
                          label: 'Admission No',
                          controller: _admissionNoController,
                          prefixIcon: Icons.numbers_outlined,
                          hint: 'Auto-generated if empty',
                        ),
                        CustomTextField(
                          label: 'Roll No',
                          controller: _rollNoController,
                          prefixIcon: Icons.format_list_numbered,
                        ),
                        CustomDropdown<String>(
                          label: 'Gender',
                          value: _gender,
                          items: _genders,
                          itemLabelBuilder: (v) => v,
                          onChanged: (v) => setState(() => _gender = v),
                          required: true,
                        ),
                        CustomDatePicker(
                          label: 'Date of Birth',
                          selectedDate: _dob,
                          onDateSelected: (date) => setState(() => _dob = date),
                        ),
                        CustomDropdown<String>(
                          label: 'Blood Group',
                          value: _bloodGroup,
                          items: _bloodGroups,
                          itemLabelBuilder: (v) => v,
                          onChanged: (v) => setState(() => _bloodGroup = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _section('Academic Details'),
                    AdaptiveFormGrid(
                      children: [
                        CustomDropdown<int>(
                          label: 'Class',
                          value: _selectedClassId,
                          items: classItems
                              .where((c) => c.id != null)
                              .map((c) => c.id!)
                              .toList(),
                          itemLabelBuilder: (id) {
                            final cls = classItems.firstWhere((c) => c.id == id);
                            final section = cls.section;
                            return section != null && section.isNotEmpty
                                ? '${cls.className} ($section)'
                                : cls.className;
                          },
                          onChanged: (v) => setState(() => _selectedClassId = v),
                          required: true,
                        ),
                        CustomDatePicker(
                          label: 'Admission Date',
                          selectedDate: _admissionDate,
                          onDateSelected: (date) =>
                              setState(() => _admissionDate = date),
                        ),
                        CustomDropdown<String>(
                          label: 'Fee Status',
                          value: _feeStatus,
                          items: _feeStatuses,
                          itemLabelBuilder: (v) => v,
                          onChanged: (v) => setState(() => _feeStatus = v),
                        ),
                        CustomDropdown<int>(
                          label: 'Status',
                          value: _status,
                          items: const [1, 0],
                          itemLabelBuilder: (v) => v == 1 ? 'Active' : 'Inactive',
                          onChanged: (v) => setState(() => _status = v ?? 1),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _section('Family & Contact'),
                    AdaptiveFormGrid(
                      children: [
                        CustomTextField(
                          label: 'Father Name',
                          controller: _fatherNameController,
                          prefixIcon: Icons.person_pin_outlined,
                          required: true,
                          validator: (v) =>
                              v?.trim().isEmpty ?? true ? 'Required' : null,
                        ),
                        CustomTextField(
                          label: 'Mother Name',
                          controller: _motherNameController,
                          prefixIcon: Icons.person_pin_outlined,
                        ),
                        CustomTextField(
                          label: 'Student Phone',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_outlined,
                        ),
                        CustomTextField(
                          label: 'Parent Phone',
                          controller: _parentPhoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.contact_phone_outlined,
                          required: !widget.isEdit,
                          validator: widget.isEdit
                              ? null
                              : (v) => v?.trim().isEmpty ?? true
                                  ? 'Required for new students'
                                  : null,
                        ),
                        CustomTextField(
                          label: 'Email',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icons.email_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      label: 'Address',
                      controller: _addressController,
                      prefixIcon: Icons.home_outlined,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              children: [
                if (!ResponsiveSize.isMobile(context)) const Spacer(),
                Expanded(
                  flex: ResponsiveSize.isMobile(context) ? 1 : 0,
                  child: OutlinedButton(
                    onPressed: () => context.go('/students'),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  flex: ResponsiveSize.isMobile(context) ? 1 : 0,
                  child: PrimaryButton(
                    label: widget.isEdit ? 'Update Student' : 'Save Student',
                    onPressed: _submit,
                    width: ResponsiveSize.isMobile(context)
                        ? double.infinity
                        : 200,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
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
      ),
    );
  }
}
