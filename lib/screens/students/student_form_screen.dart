import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/parent_model.dart';
import '../../models/student_model.dart';
import '../../providers/student_provider.dart';
import '../../providers/transport_provider.dart';
import '../../repositories/student_repository.dart';
import '../../repositories/parent_repository.dart';
import '../../repositories/user_repository.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class StudentFormScreen extends StatefulWidget {
  final int? studentId;
  final bool fromAdministrator;

  const StudentFormScreen({
    super.key,
    this.studentId,
    this.fromAdministrator = false,
  });

  bool get isEdit => studentId != null;

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _parentRepository = ParentRepository();

  String get _returnRoute =>
      widget.fromAdministrator ? '/administrator' : '/students';

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _admissionNoController = TextEditingController();
  final _rollNoController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _motherNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _parentPhoneController = TextEditingController();
  final _parentEmailController = TextEditingController();
  final _parentUsernameController = TextEditingController();
  final _parentPasswordController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _gender;
  String? _bloodGroup;
  String? _feeStatus;
  int? _selectedClassId;
  int? _selectedVehicleId;
  int _status = 1;
  DateTime? _dob;
  DateTime? _admissionDate;
  bool _isLoading = false;
  bool _isInitializing = true;
  String? _initializationError;
  String? _referenceWarning;
  StudentModel? _existing;
  List<ParentModel> _parents = const [];

  final _genders = ['Male', 'Female'];
  final _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final _feeStatuses = ['Paid', 'Unpaid', 'Pending', 'Partial'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    if (mounted) {
      setState(() {
        _isInitializing = true;
        _initializationError = null;
        _referenceWarning = null;
      });
    }

    final provider = context.read<StudentProvider>();
    final transportProvider = context.read<TransportProvider>();

    try {
      await Future.wait([
        provider.fetchSummary(),
        transportProvider.loadVehicles(),
        _parentRepository.getAllParents().then((parents) {
          _parents = parents;
        }),
      ]).timeout(const Duration(seconds: 20));

      if (provider.errorMessage != null) {
        throw StateError(provider.errorMessage!);
      }

      if (widget.isEdit) {
        await _loadExistingStudent(provider, transportProvider);
      } else {
        _admissionDate = DateTime.now();
        _feeStatus = 'Unpaid';
        _gender = 'Male';
      }
    } on TimeoutException {
      _initializationError =
          'Loading student form data took too long. Please try again.';
    } catch (error) {
      _initializationError = 'Failed to load student form data: $error';
    } finally {
      if (mounted) {
        setState(() => _isInitializing = false);
      }
    }
  }

  Future<void> _loadExistingStudent(
    StudentProvider provider,
    TransportProvider transportProvider,
  ) async {
    final student = await provider.getStudentById(widget.studentId!);
    if (student == null) {
      throw StateError('Student record was not found.');
    }
    if (!mounted) return;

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
    final studentAccount = await UserRepository().getUserByEmail(
      student.email ?? '',
    );
    _usernameController.text = studentAccount?.username ?? '';
    _addressController.text = student.address ?? '';
    _gender = student.gender;
    _bloodGroup = student.bloodGroup;
    _feeStatus = student.feeStatus;
    final classExists =
        student.classId != null &&
        provider.classes.any((classModel) => classModel.id == student.classId);
    if (classExists) {
      _selectedClassId = student.classId;
    } else {
      _selectedClassId = null;
      _referenceWarning =
          'The class linked to this student no longer exists. Please select a class before saving.';
    }
    _status = student.status;
    if (student.dateOfBirth != null) {
      _dob = DateTime.tryParse(student.dateOfBirth!);
    }
    if (student.admissionDate != null) {
      _admissionDate = DateTime.tryParse(student.admissionDate!);
    }
    if (student.parentId != null) {
      final parent =
          _parents.where((p) => p.id == student.parentId).firstOrNull ??
          await _parentRepository.getParentById(student.parentId!);
      if (parent?.phone != null) {
        _parentPhoneController.text = parent!.phone!;
      }
      _parentEmailController.text = parent?.email ?? '';
      final parentAccount = await UserRepository().getUserByEmail(
        parent?.email ?? '',
      );
      _parentUsernameController.text = parentAccount?.username ?? '';
    }
    if (student.id != null) {
      await transportProvider.fetchAssignments(
        studentId: student.id,
        status: 'active',
      );
      if (transportProvider.assignments.isNotEmpty) {
        final assignedVehicleId = transportProvider.assignments.first.vehicleId;
        final vehicleExists = transportProvider.vehicles.any(
          (vehicle) => int.tryParse(vehicle.id ?? '') == assignedVehicleId,
        );
        if (vehicleExists) {
          _selectedVehicleId = assignedVehicleId;
        } else {
          _selectedVehicleId = null;
          _referenceWarning = [
            _referenceWarning,
            'The assigned vehicle is no longer available. Select another vehicle or leave transport blank.',
          ].whereType<String>().join('\n');
        }
      }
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
    _parentEmailController.dispose();
    _parentUsernameController.dispose();
    _parentPasswordController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClassId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a class')));
      return;
    }

    setState(() => _isLoading = true);

    final provider = context.read<StudentProvider>();
    final transportProvider = context.read<TransportProvider>();
    var success = false;
    String? failureMessage;

    try {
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

      success = await provider.saveStudent(
        student: student,
        parentPhone: _parentPhoneController.text.trim(),
        parentEmail: _parentEmailController.text.trim(),
        isEdit: widget.isEdit,
      );
      if (success && _passwordController.text.isNotEmpty) {
        await UserRepository().upsertCredentials(
          role: 'student',
          username: _usernameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          phone: _phoneController.text.trim(),
        );
      }
      if (success && _parentPasswordController.text.isNotEmpty) {
        await UserRepository().upsertCredentials(
          role: 'parent',
          username: _parentUsernameController.text,
          email: _parentEmailController.text,
          password: _parentPasswordController.text,
          phone: _parentPhoneController.text.trim(),
        );
      }
      if (success) {
        final savedStudentId = widget.isEdit
            ? _existing?.id
            : (await StudentRepository().getStudentByEmail(
                _emailController.text,
              ))?.id;
        if (savedStudentId != null) {
          if (_selectedVehicleId == null) {
            await transportProvider.removeStudent(savedStudentId);
          } else {
            await transportProvider.assignStudent(
              studentId: savedStudentId,
              vehicleId: _selectedVehicleId!,
              startDate: _admissionDate ?? DateTime.now(),
            );
          }
        }
      }
    } catch (error) {
      failureMessage = 'Save failed: $error';
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? widget.isEdit
                    ? 'Student updated successfully'
                    : 'Student added successfully'
              : failureMessage ?? provider.errorMessage ?? 'Save failed',
        ),
        backgroundColor: success ? Colors.green : null,
      ),
    );

    if (success && mounted) {
      context.go(_returnRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return const LoadingWidget();
    }

    final provider = context.watch<StudentProvider>();
    final transportProvider = context.watch<TransportProvider>();
    final classItems = provider.classes;

    if (_initializationError != null) {
      return _buildBootstrapState(
        icon: Icons.error_outline,
        title: 'Student form could not load',
        message: _initializationError!,
        buttonLabel: 'Retry',
        onPressed: _loadData,
      );
    }

    if (classItems.isEmpty) {
      return _buildBootstrapState(
        icon: Icons.class_outlined,
        title: 'No classes found',
        message:
            'Please create at least one class before ${widget.isEdit ? 'editing this student' : 'adding a student'}. The class dropdown is required.',
        buttonLabel: 'Retry',
        onPressed: _loadData,
      );
    }

    if (_isLoading) {
      return const LoadingWidget();
    }

    final classIds = classItems
        .where((classModel) => classModel.id != null)
        .map((classModel) => classModel.id!)
        .toList();
    final selectedClassValue = classIds.contains(_selectedClassId)
        ? _selectedClassId
        : null;
    final activeVehicleIds = transportProvider.vehicles
        .where((vehicle) => vehicle.status == 'active')
        .map((vehicle) => int.tryParse(vehicle.id ?? ''))
        .whereType<int>()
        .toList();
    final selectedVehicleValue = activeVehicleIds.contains(_selectedVehicleId)
        ? _selectedVehicleId
        : null;
    final selectedGenderValue = _genders.contains(_gender) ? _gender : null;
    final selectedBloodGroupValue = _bloodGroups.contains(_bloodGroup)
        ? _bloodGroup
        : null;
    final selectedFeeStatusValue = _feeStatuses.contains(_feeStatus)
        ? _feeStatus
        : null;

    return Scaffold(
      appBar: CustomAppBar(
        title: widget.isEdit ? 'Edit Student' : 'Add Student',
        onBackPressed: () => context.go(_returnRoute),
      ),
      body: SingleChildScrollView(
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
                showBackButton: false,
              ),
            const SizedBox(height: AppSpacing.xl),
            if (_referenceWarning != null) ...[
              _buildReferenceWarning(_referenceWarning!),
              const SizedBox(height: AppSpacing.lg),
            ],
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
                          value: selectedGenderValue,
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
                          value: selectedBloodGroupValue,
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
                          value: selectedClassValue,
                          items: classIds,
                          itemLabelBuilder: (id) {
                            final cls = classItems.firstWhere(
                              (c) => c.id == id,
                            );
                            final section = cls.section;
                            return section != null && section.isNotEmpty
                                ? '${cls.className} ($section)'
                                : cls.className;
                          },
                          onChanged: (v) =>
                              setState(() => _selectedClassId = v),
                          required: true,
                        ),
                        _readOnlyField(
                          label: 'Section',
                          value: _sectionLabel(classItems, selectedClassValue),
                          icon: Icons.segment_rounded,
                        ),
                        CustomDatePicker(
                          label: 'Admission Date',
                          selectedDate: _admissionDate,
                          onDateSelected: (date) =>
                              setState(() => _admissionDate = date),
                        ),
                        CustomDropdown<String>(
                          label: 'Fee Status',
                          value: selectedFeeStatusValue,
                          items: _feeStatuses,
                          itemLabelBuilder: (v) => v,
                          onChanged: (v) => setState(() => _feeStatus = v),
                        ),
                        CustomDropdown<int>(
                          label: 'Status',
                          value: _status,
                          items: const [1, 0],
                          itemLabelBuilder: (v) =>
                              v == 1 ? 'Active' : 'Inactive',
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
                          required: true,
                          validator: (value) =>
                              value == null || !value.isValidEmail()
                              ? 'Enter a valid email'
                              : null,
                        ),
                        CustomTextField(
                          label: 'Student Login Username',
                          controller: _usernameController,
                          prefixIcon: Icons.account_circle_outlined,
                          required: true,
                          validator: (value) =>
                              value == null || value.trim().length < 3
                              ? 'Use at least 3 characters'
                              : null,
                        ),
                        CustomTextField(
                          label: 'Parent Email',
                          controller: _parentEmailController,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icons.alternate_email_rounded,
                          required: !widget.isEdit,
                          validator: (value) {
                            if (widget.isEdit &&
                                (value == null || value.trim().isEmpty)) {
                              return null;
                            }
                            return value == null || !value.isValidEmail()
                                ? 'Enter a valid parent email'
                                : null;
                          },
                        ),
                        CustomTextField(
                          label: 'Parent Login Username',
                          controller: _parentUsernameController,
                          prefixIcon: Icons.account_circle_outlined,
                          required: true,
                          validator: (value) =>
                              value == null || value.trim().length < 3
                              ? 'Use at least 3 characters'
                              : null,
                        ),
                        CustomTextField(
                          label: widget.isEdit
                              ? 'New Parent Password (optional)'
                              : 'Parent Login Password',
                          controller: _parentPasswordController,
                          obscureText: true,
                          required: !widget.isEdit,
                          validator: (value) {
                            if (!widget.isEdit &&
                                (value == null || value.length < 6)) {
                              return 'Use at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        CustomTextField(
                          label: widget.isEdit
                              ? 'New Password (optional)'
                              : 'Login Password',
                          controller: _passwordController,
                          obscureText: true,
                          required: !widget.isEdit,
                          validator: (value) {
                            if (!widget.isEdit &&
                                (value == null || value.length < 6)) {
                              return 'Use at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        CustomTextField(
                          label: 'Confirm Password',
                          controller: _confirmPasswordController,
                          obscureText: true,
                          required: !widget.isEdit,
                          validator: (value) =>
                              value != _passwordController.text
                              ? 'Passwords do not match'
                              : null,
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
                    const SizedBox(height: AppSpacing.xl),
                    _section('Transport'),
                    CustomDropdown<int>(
                      label: 'Assigned Vehicle',
                      value: selectedVehicleValue,
                      items: activeVehicleIds,
                      itemLabelBuilder: (id) {
                        final vehicle = transportProvider.vehicles.firstWhere(
                          (vehicle) => int.tryParse(vehicle.id ?? '') == id,
                        );
                        return '${vehicle.vehicleNumber} • ${vehicle.route}';
                      },
                      onChanged: (value) =>
                          setState(() => _selectedVehicleId = value),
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
                    onPressed: () => context.go(_returnRoute),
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
    ),
  );
}

  Widget _buildBootstrapState({
    required IconData icon,
    required String title,
    required String message,
    required String buttonLabel,
    required VoidCallback onPressed,
  }) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.isEdit ? 'Edit Student' : 'Add Student',
        onBackPressed: () => context.go(_returnRoute),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: widget.isEdit ? 'Edit Student' : 'Add Student',
              subtitle: widget.isEdit
                  ? 'Update student record'
                  : 'Register a new student',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.xl),
            EmptyState(
              icon: icon,
              title: title,
              message: message,
              buttonLabel: buttonLabel,
              onButtonPressed: onPressed,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReferenceWarning(String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppTheme.warning),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _readOnlyField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.titleMedium?.copyWith(
            color: AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        InputDecorator(
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20, color: AppTheme.textMuted),
          ),
          child: Text(
            value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  String _sectionLabel(List<dynamic> classItems, int? classId) {
    if (classId == null) return 'Select class first';
    final classModel = classItems.where((c) => c.id == classId).firstOrNull;
    final section = classModel?.section;
    return section != null && section.isNotEmpty ? section : 'Not specified';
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
