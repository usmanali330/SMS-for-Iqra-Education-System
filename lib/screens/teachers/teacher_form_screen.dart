import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/teacher_model.dart';
import '../../providers/teacher_provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/subject_provider.dart';
import '../../repositories/class_repository.dart';
import '../../repositories/subject_repository.dart';
import '../../repositories/teacher_repository.dart';
import '../../repositories/user_repository.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class TeacherFormScreen extends StatefulWidget {
  final int? teacherId;
  final bool fromAdministrator;

  const TeacherFormScreen({
    super.key,
    this.teacherId,
    this.fromAdministrator = false,
  });
  bool get isEdit => teacherId != null;

  @override
  State<TeacherFormScreen> createState() => _TeacherFormScreenState();
}

class _TeacherFormScreenState extends State<TeacherFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String get _returnRoute =>
      widget.fromAdministrator ? '/administrator' : '/teachers';
  static final RegExp _phoneInputPattern = RegExp(r'^\+?\d{0,15}$');
  static final RegExp _validPhonePattern = RegExp(r'^\+?\d{7,15}$');
  final _nameController = TextEditingController();
  final _teacherIdController = TextEditingController();
  final _employeeIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _qualificationController = TextEditingController();
  final _designationController = TextEditingController();
  final _salaryController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  int _status = 1;
  int? _selectedClassId;
  final Set<int> _selectedSubjectIds = {};
  DateTime? _joiningDate;
  bool _loading = false;
  bool _init = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final classProvider = context.read<ClassProvider>();
    final subjectProvider = context.read<SubjectProvider>();
    if (classProvider.classes.isEmpty) await classProvider.fetchClasses();
    if (subjectProvider.subjects.isEmpty) {
      await subjectProvider.fetchAllSubjects(refresh: true);
    }
    if (widget.isEdit) {
      if (!mounted) return;
      final teacher = await context.read<TeacherProvider>().getTeacherById(
        widget.teacherId!,
      );
      if (teacher != null && mounted) {
        _nameController.text = teacher.name;
        _teacherIdController.text = teacher.teacherId ?? '';
        _employeeIdController.text = teacher.employeeId ?? '';
        _emailController.text = teacher.email ?? '';
        final account = await UserRepository().getUserByEmail(
          teacher.email ?? '',
        );
        _usernameController.text = account?.username ?? '';
        _phoneController.text = teacher.phone ?? '';
        _qualificationController.text = teacher.qualification ?? '';
        _designationController.text = teacher.designation ?? '';
        _salaryController.text = teacher.salary?.toString() ?? '';
        _addressController.text = teacher.address ?? '';
        _status = teacher.status;
        if (teacher.joiningDate != null) {
          _joiningDate = DateTime.tryParse(teacher.joiningDate!);
        }
        _selectedClassId = classProvider.classes
            .where(
              (c) =>
                  c.classTeacher?.toLowerCase() == teacher.name.toLowerCase(),
            )
            .map((c) => c.id)
            .firstOrNull;
        _selectedSubjectIds.addAll(
          subjectProvider.subjects
              .where((subject) => subject.teacherId == teacher.id)
              .map((subject) => subject.id)
              .whereType<int>(),
        );
      }
    }
    if (mounted) setState(() => _init = false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _teacherIdController.dispose();
    _employeeIdController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _qualificationController.dispose();
    _designationController.dispose();
    _salaryController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final provider = context.read<TeacherProvider>();
    final teacher = TeacherModel(
      id: widget.teacherId,
      teacherId: _teacherIdController.text.trim().isEmpty
          ? 'TCH-${DateTime.now().millisecondsSinceEpoch}'
          : _teacherIdController.text.trim(),
      employeeId: _employeeIdController.text.trim().isEmpty
          ? 'EMP-${DateTime.now().millisecondsSinceEpoch}'
          : _employeeIdController.text.trim(),
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      qualification: _qualificationController.text.trim(),
      designation: _designationController.text.trim(),
      joiningDate: _joiningDate?.toIso8601String().split('T').first,
      salary: double.tryParse(_salaryController.text.trim()),
      address: _addressController.text.trim(),
      status: _status,
    );
    final success = await provider.saveTeacher(teacher, isEdit: widget.isEdit);
    if (success && _passwordController.text.isNotEmpty) {
      await UserRepository().upsertCredentials(
        role: 'teacher',
        username: _usernameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        phone: _phoneController.text.trim(),
      );
    }
    if (success) {
      final persisted = await TeacherRepository().getTeacherByEmail(
        _emailController.text,
      );
      if (persisted?.id != null) {
        if (_selectedClassId != null) {
          final assignedClass = await ClassRepository().getClassById(
            _selectedClassId!,
          );
          if (assignedClass != null) {
            await ClassRepository().updateClass(
              assignedClass.copyWith(classTeacher: persisted!.name),
            );
          }
        }
        final subjectRepository = SubjectRepository();
        if (mounted) {
          final provider = context.read<SubjectProvider>();
          for (final subject in provider.subjects) {
            if (subject.id != null && _selectedSubjectIds.contains(subject.id)) {
              await subjectRepository.updateSubject(
                subject.copyWith(teacherId: persisted!.id),
              );
            }
          }
        }
      }
    }
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Teacher saved' : provider.errorMessage ?? 'Failed',
        ),
      ),
    );
    if (success) context.go(_returnRoute);
  }

  TextEditingValue _formatPhoneInput(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.trim();
    if (_phoneInputPattern.hasMatch(text)) {
      return newValue.copyWith(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
        composing: TextRange.empty,
      );
    }
    return oldValue;
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return null;
    if (!_validPhonePattern.hasMatch(phone)) {
      return 'Enter 7-15 digits; only an optional leading + is allowed';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_init || _loading) return const LoadingWidget();
    final classProvider = context.watch<ClassProvider>();
    final subjectProvider = context.watch<SubjectProvider>();
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.isEdit ? 'Edit Teacher' : 'Add Teacher',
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
                title: widget.isEdit ? 'Edit Teacher' : 'Add Teacher',
                subtitle: 'Faculty registration',
                showBackButton: false,
              ),
            const SizedBox(height: AppSpacing.xl),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: AdaptiveFormGrid(
                  children: [
                    CustomTextField(
                      label: 'Full Name',
                      controller: _nameController,
                      required: true,
                      validator: (v) =>
                          v?.trim().isEmpty ?? true ? 'Required' : null,
                    ),
                    CustomTextField(
                      label: 'Teacher ID',
                      controller: _teacherIdController,
                    ),
                    CustomTextField(
                      label: 'Employee ID',
                      controller: _employeeIdController,
                    ),
                    CustomTextField(
                      label: 'Email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      required: true,
                      validator: (value) =>
                          value == null || !value.isValidEmail()
                          ? 'Enter a valid email'
                          : null,
                    ),
                    CustomTextField(
                      label: 'Login Username',
                      controller: _usernameController,
                      prefixIcon: Icons.account_circle_outlined,
                      required: true,
                      validator: (value) =>
                          value == null || value.trim().length < 3
                          ? 'Use at least 3 characters'
                          : null,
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
                      validator: (value) => value != _passwordController.text
                          ? 'Passwords do not match'
                          : null,
                    ),
                    CustomTextField(
                      label: 'Phone',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        TextInputFormatter.withFunction(_formatPhoneInput),
                        LengthLimitingTextInputFormatter(16),
                      ],
                      validator: _validatePhone,
                    ),
                    CustomTextField(
                      label: 'Qualification',
                      controller: _qualificationController,
                    ),
                    CustomDropdown<int>(
                      label: 'Assigned Class',
                      value: _selectedClassId,
                      items: classProvider.classes
                          .map((classModel) => classModel.id)
                          .whereType<int>()
                          .toList(),
                      itemLabelBuilder: (id) => classProvider.classLabel(
                        classProvider.classes.firstWhere((c) => c.id == id),
                      ),
                      onChanged: (value) => setState(() {
                        _selectedClassId = value;
                        _selectedSubjectIds.removeWhere(
                          (id) => !subjectProvider.subjects.any(
                            (subject) =>
                                subject.id == id && subject.classId == value,
                          ),
                        );
                      }),
                    ),
                    CustomTextField(
                      label: 'Designation',
                      controller: _designationController,
                    ),
                    CustomTextField(
                      label: 'Salary',
                      controller: _salaryController,
                      keyboardType: TextInputType.number,
                    ),
                    CustomDatePicker(
                      label: 'Joining Date',
                      selectedDate: _joiningDate,
                      onDateSelected: (d) => setState(() => _joiningDate = d),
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
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assigned Subjects',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (_selectedClassId == null)
                      const Text('Select a class to choose its subjects')
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: subjectProvider.subjects
                            .where(
                              (subject) => subject.classId == _selectedClassId,
                            )
                            .map(
                              (subject) => FilterChip(
                                label: Text(subject.subjectName),
                                selected:
                                    subject.id != null &&
                                    _selectedSubjectIds.contains(subject.id),
                                onSelected: subject.id == null
                                    ? null
                                    : (selected) => setState(() {
                                        if (selected) {
                                          _selectedSubjectIds.add(subject.id!);
                                        } else {
                                          _selectedSubjectIds.remove(
                                            subject.id,
                                          );
                                        }
                                      }),
                              ),
                            )
                            .toList(),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            CustomTextField(
              label: 'Address',
              controller: _addressController,
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () => context.go(_returnRoute),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 16),
                PrimaryButton(
                  label: widget.isEdit ? 'Update' : 'Save',
                  onPressed: _submit,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
}
