import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/subject_model.dart';
import '../../models/class_model.dart';
import '../../models/teacher_model.dart';
import '../../providers/subject_provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/teacher_provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class AssociateSubjectScreen extends StatefulWidget {
  const AssociateSubjectScreen({super.key});

  @override
  State<AssociateSubjectScreen> createState() => _AssociateSubjectScreenState();
}

class _AssociateSubjectScreenState extends State<AssociateSubjectScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SubjectProvider>().fetchAllSubjects();
      context.read<ClassProvider>().fetchAllClasses();
      context.read<TeacherProvider>().fetchAllTeachers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<SubjectProvider, ClassProvider, TeacherProvider>(
      builder: (context, subjectProvider, classProvider, teacherProvider, child) {
        if (subjectProvider.isLoading || classProvider.isLoading || teacherProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Scaffold(
          appBar: const CustomAppBar(title: 'Associate Subjects'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ModuleHeader(
                  title: 'Associate Subjects',
                  subtitle: 'Map subjects to classes and assign teachers',
                  showBackButton: false,
                  actions: [
                    PrimaryButton(
                      label: 'Add Mapping',
                      onPressed: () => _showMappingDialog(context, null),
                      icon: Icons.link,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                _buildMappingTable(subjectProvider, classProvider, teacherProvider),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMappingTable(
    SubjectProvider subjectProvider,
    ClassProvider classProvider,
    TeacherProvider teacherProvider,
  ) {
    if (subjectProvider.subjects.isEmpty) {
      return const EmptyState(
        icon: Icons.subject,
        title: 'No Subjects Mapped',
        message: 'Click "Add Mapping" to start associating subjects with classes.',
      );
    }

    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Class')),
            DataColumn(label: Text('Section')),
            DataColumn(label: Text('Subject')),
            DataColumn(label: Text('Assigned Teacher')),
            DataColumn(label: Text('Actions')),
          ],
          rows: subjectProvider.subjects.map((subject) {
            final cls = classProvider.classes.firstWhere(
              (c) => c.id == subject.classId,
              orElse: () => ClassModel(className: 'Unknown'),
            );
            final teacher = teacherProvider.teachers.firstWhere(
              (t) => t.id == subject.teacherId,
              orElse: () => TeacherModel(name: 'Unassigned'),
            );
            return _buildRow(subject, cls, teacher);
          }).toList(),
        ),
      ),
    );
  }

  DataRow _buildRow(SubjectModel subject, ClassModel cls, TeacherModel teacher) {
    return DataRow(
      cells: [
        DataCell(Text(cls.className)),
        DataCell(Text(cls.section ?? '-')),
        DataCell(Text(subject.subjectName)),
        DataCell(Text(teacher.name)),
        DataCell(
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit, size: 20),
                onPressed: () => _showMappingDialog(context, subject),
              ),
              IconButton(
                icon: const Icon(Icons.delete, size: 20, color: AppTokens.error),
                onPressed: () => _deleteMapping(subject),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showMappingDialog(BuildContext context, SubjectModel? subject) {
    showDialog(
      context: context,
      builder: (context) => SubjectMappingDialog(subject: subject),
    );
  }

  void _deleteMapping(SubjectModel subject) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Mapping'),
        content: Text('Are you sure you want to delete the mapping for ${subject.subjectName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTokens.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await context.read<SubjectProvider>().deleteSubject(subject.id!);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mapping deleted successfully')),
        );
      }
    }
  }
}

class SubjectMappingDialog extends StatefulWidget {
  final SubjectModel? subject;
  const SubjectMappingDialog({super.key, this.subject});

  @override
  State<SubjectMappingDialog> createState() => _SubjectMappingDialogState();
}

class _SubjectMappingDialogState extends State<SubjectMappingDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _codeController;
  late TextEditingController _marksController;
  int? _selectedClassId;
  int? _selectedTeacherId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.subject?.subjectName);
    _codeController = TextEditingController(text: widget.subject?.subjectCode);
    _marksController = TextEditingController(text: widget.subject?.totalMarks?.toString());
    _selectedClassId = widget.subject?.classId;
    _selectedTeacherId = widget.subject?.teacherId;
  }

  @override
  Widget build(BuildContext context) {
    final classProvider = context.watch<ClassProvider>();
    final teacherProvider = context.watch<TeacherProvider>();

    return AlertDialog(
      title: Text(widget.subject == null ? 'Add Subject Mapping' : 'Edit Subject Mapping'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Subject Name'),
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(labelText: 'Subject Code'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _marksController,
                decoration: const InputDecoration(labelText: 'Total Marks'),
                keyboardType: TextInputType.number,
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<int>(
                key: ValueKey(
                  'associate-class-$_selectedClassId-${classProvider.classes.map((c) => c.id).join(",")}',
                ),
                initialValue: {
                  for (final c in classProvider.classes)
                    if (c.id != null) c.id!: c,
                }.containsKey(_selectedClassId)
                    ? _selectedClassId
                    : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Class'),
                items: {
                  for (final c in classProvider.classes)
                    if (c.id != null) c.id!: c,
                }.values.map((c) {
                  return DropdownMenuItem(
                    value: c.id,
                    child: Text(
                      '${c.className} - ${c.section}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedClassId = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<int>(
                key: ValueKey(
                  'associate-teacher-$_selectedTeacherId-${teacherProvider.teachers.map((t) => t.id).join(",")}',
                ),
                initialValue: {
                  for (final t in teacherProvider.teachers)
                    if (t.id != null) t.id!: t,
                }.containsKey(_selectedTeacherId)
                    ? _selectedTeacherId
                    : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Teacher'),
                items: {
                  for (final t in teacherProvider.teachers)
                    if (t.id != null) t.id!: t,
                }.values.map((t) {
                  return DropdownMenuItem(
                    value: t.id,
                    child: Text(t.name, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedTeacherId = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }

  void _save() async {
    if (_formKey.currentState?.validate() ?? false) {
      final subject = SubjectModel(
        id: widget.subject?.id,
        subjectName: _nameController.text,
        subjectCode: _codeController.text,
        totalMarks: int.tryParse(_marksController.text),
        classId: _selectedClassId,
        teacherId: _selectedTeacherId,
      );

      final provider = context.read<SubjectProvider>();
      bool success;
      if (widget.subject == null) {
        success = await provider.addSubject(subject);
      } else {
        success = await provider.updateSubject(subject);
      }

      if (success && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.subject == null ? 'Added successfully' : 'Updated successfully')),
        );
      }
    }
  }
}
