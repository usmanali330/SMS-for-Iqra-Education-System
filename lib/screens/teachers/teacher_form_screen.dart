import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/teacher_model.dart';
import '../../providers/teacher_provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class TeacherFormScreen extends StatefulWidget {
  final int? teacherId;
  const TeacherFormScreen({super.key, this.teacherId});
  bool get isEdit => teacherId != null;

  @override
  State<TeacherFormScreen> createState() => _TeacherFormScreenState();
}

class _TeacherFormScreenState extends State<TeacherFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _teacherIdController = TextEditingController();
  final _employeeIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _qualificationController = TextEditingController();
  final _designationController = TextEditingController();
  final _salaryController = TextEditingController();
  final _addressController = TextEditingController();
  int _status = 1;
  DateTime? _joiningDate;
  bool _loading = false;
  bool _init = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (widget.isEdit) {
      final teacher = await context.read<TeacherProvider>().getTeacherById(widget.teacherId!);
      if (teacher != null && mounted) {
        _nameController.text = teacher.name;
        _teacherIdController.text = teacher.teacherId ?? '';
        _employeeIdController.text = teacher.employeeId ?? '';
        _emailController.text = teacher.email ?? '';
        _phoneController.text = teacher.phone ?? '';
        _qualificationController.text = teacher.qualification ?? '';
        _designationController.text = teacher.designation ?? '';
        _salaryController.text = teacher.salary?.toString() ?? '';
        _addressController.text = teacher.address ?? '';
        _status = teacher.status;
        if (teacher.joiningDate != null) {
          _joiningDate = DateTime.tryParse(teacher.joiningDate!);
        }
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
    _phoneController.dispose();
    _qualificationController.dispose();
    _designationController.dispose();
    _salaryController.dispose();
    _addressController.dispose();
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
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Teacher saved' : provider.errorMessage ?? 'Failed')),
    );
    if (success) context.go('/teachers');
  }

  @override
  Widget build(BuildContext context) {
    if (_init || _loading) return const LoadingWidget();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: widget.isEdit ? 'Edit Teacher' : 'Add Teacher',
              subtitle: 'Faculty registration',
            ),
            const SizedBox(height: AppSpacing.xl),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: AdaptiveFormGrid(
                  children: [
                    CustomTextField(label: 'Full Name', controller: _nameController, required: true,
                      validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null),
                    CustomTextField(label: 'Teacher ID', controller: _teacherIdController),
                    CustomTextField(label: 'Employee ID', controller: _employeeIdController),
                    CustomTextField(label: 'Email', controller: _emailController, keyboardType: TextInputType.emailAddress),
                    CustomTextField(label: 'Phone', controller: _phoneController, keyboardType: TextInputType.phone),
                    CustomTextField(label: 'Qualification', controller: _qualificationController),
                    CustomTextField(label: 'Designation', controller: _designationController),
                    CustomTextField(label: 'Salary', controller: _salaryController, keyboardType: TextInputType.number),
                    CustomDatePicker(label: 'Joining Date', selectedDate: _joiningDate,
                      onDateSelected: (d) => setState(() => _joiningDate = d)),
                    CustomDropdown<int>(label: 'Status', value: _status, items: const [1, 0],
                      itemLabelBuilder: (v) => v == 1 ? 'Active' : 'Inactive',
                      onChanged: (v) => setState(() => _status = v ?? 1)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            CustomTextField(label: 'Address', controller: _addressController, maxLines: 2),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              children: [
                OutlinedButton(onPressed: () => context.go('/teachers'), child: const Text('Cancel')),
                const SizedBox(width: 16),
                PrimaryButton(label: widget.isEdit ? 'Update' : 'Save', onPressed: _submit),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
