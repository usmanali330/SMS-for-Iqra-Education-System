import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/class_model.dart';
import '../../providers/class_provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class ClassFormScreen extends StatefulWidget {
  final int? classId;
  final bool fromAdministrator;

  const ClassFormScreen({
    super.key,
    this.classId,
    this.fromAdministrator = false,
  });
  bool get isEdit => classId != null;

  @override
  State<ClassFormScreen> createState() => _ClassFormScreenState();
}

class _ClassFormScreenState extends State<ClassFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String get _returnRoute =>
      widget.fromAdministrator ? '/administrator' : '/classes';
  final _nameController = TextEditingController();
  final _teacherController = TextEditingController();
  final _roomController = TextEditingController();
  final _capacityController = TextEditingController();
  final _customSectionController = TextEditingController();
  String? _section;
  bool _loading = false;
  bool _init = true;
  static const _customSectionValue = '__custom__';
  final _sections = ['A', 'B', 'C', 'D'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (widget.isEdit) {
      if (!mounted) return;
      final cls = await context.read<ClassProvider>().getClassById(
        widget.classId!,
      );
      if (cls != null && mounted) {
        _nameController.text = cls.className;
        final savedSection = cls.section?.trim();
        if (savedSection != null &&
            savedSection.isNotEmpty &&
            !_sections.contains(savedSection)) {
          _section = _customSectionValue;
          _customSectionController.text = savedSection;
        } else {
          _section = savedSection;
        }
        _teacherController.text = cls.classTeacher ?? '';
        _roomController.text = cls.roomNo ?? '';
        _capacityController.text = cls.capacity?.toString() ?? '';
      }
    } else {
      _section = 'A';
    }
    if (mounted) setState(() => _init = false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _teacherController.dispose();
    _roomController.dispose();
    _capacityController.dispose();
    _customSectionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final provider = context.read<ClassProvider>();
    final model = ClassModel(
      id: widget.classId,
      className: _nameController.text.trim(),
      section: _section == _customSectionValue
          ? _customSectionController.text.trim()
          : _section,
      classTeacher: _teacherController.text.trim(),
      roomNo: _roomController.text.trim(),
      capacity: int.tryParse(_capacityController.text.trim()),
    );
    final success = await provider.saveClass(model, isEdit: widget.isEdit);
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Class saved' : provider.errorMessage ?? 'Failed',
        ),
      ),
    );
    if (success) context.go(_returnRoute);
  }

  @override
  Widget build(BuildContext context) {
    if (_init || _loading) return const LoadingWidget();
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.isEdit ? 'Edit Class' : 'Add Class',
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
                title: widget.isEdit ? 'Edit Class' : 'Add Class',
                subtitle: 'Classroom configuration',
                showBackButton: false,
              ),
              const SizedBox(height: AppSpacing.xl),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: AdaptiveFormGrid(
                    children: [
                      CustomTextField(
                        label: 'Class Name',
                        controller: _nameController,
                        required: true,
                        validator: (v) =>
                            v?.trim().isEmpty ?? true ? 'Required' : null,
                      ),
                      CustomDropdown<String>(
                        label: 'Section',
                        value: _section,
                        items: [..._sections, _customSectionValue],
                        itemLabelBuilder: (v) =>
                            v == _customSectionValue ? '+ Add Section' : v,
                        onChanged: (v) => setState(() => _section = v),
                        required: true,
                      ),
                      if (_section == _customSectionValue)
                        CustomTextField(
                          label: 'New Section Name',
                          controller: _customSectionController,
                          required: true,
                          validator: (value) => value?.trim().isEmpty ?? true
                              ? 'Section name is required'
                              : null,
                        ),
                      CustomTextField(
                        label: 'Class Teacher',
                        controller: _teacherController,
                      ),
                      CustomTextField(
                        label: 'Room No',
                        controller: _roomController,
                      ),
                      CustomTextField(
                        label: 'Capacity',
                        controller: _capacityController,
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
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
