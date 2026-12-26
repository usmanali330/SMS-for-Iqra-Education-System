import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/student_model.dart';
import '../../providers/student_provider.dart';
import '../../repositories/student_repository.dart';
import '../../themes/app_tokens.dart';
import '../../services/task_inquiry_service.dart';
import '../../repositories/class_repository.dart';
import '../../repositories/family_repository.dart';
import '../../services/student_document_service.dart';
import 'package:file_picker/file_picker.dart';
import '../../repositories/admission_repository.dart';
import '../../providers/providers.dart';
import '../../services/admission_form_pdf_service.dart';
import '../../services/pdf_output_service.dart';

class StudentFormScreen extends StatefulWidget {
  final int? studentId;
  final bool fromAdministrator;
  final int? inquiryId;
  final bool reopenAsReadmission;

  const StudentFormScreen({
    super.key,
    this.studentId,
    this.fromAdministrator = false,
    this.inquiryId,
    this.reopenAsReadmission = false,
  });

  bool get isEdit => studentId != null;

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _admissionNoController = TextEditingController();
  final _registrationDateController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _dobController = TextEditingController();
  final _dobWordsController = TextEditingController();
  final _formBController = TextEditingController();
  final _castController = TextEditingController();
  final _religionController = TextEditingController(text: 'Islam');
  final _nationalityController = TextEditingController(text: 'Pakistani');
  final _mobileNoController = TextEditingController();
  final _emailController = TextEditingController();
  final _whatsappNoController = TextEditingController();
  final _guardianNameController = TextEditingController();
  final _fatherOccupationController = TextEditingController();
  final _fatherNicController = TextEditingController();
  final _motherNicController = TextEditingController();
  final _dependentsController = TextEditingController();
  final _presentAddressController = TextEditingController();
  final _sessionController = TextEditingController();
  final _classAppliedController = TextEditingController();
  final _motherNameController = TextEditingController();
  final _motherMobileController = TextEditingController();
  final _motherOccupationController = TextEditingController();
  final _previousSchoolController = TextEditingController();
  final _previousClassController = TextEditingController();
  final _slcController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _medicalController = TextEditingController();
  final _guardianRelationshipController = TextEditingController();
  final _declarationParentController = TextEditingController();

  final _repository = StudentRepository();
  DateTime? _registrationDate;
  DateTime? _dateOfBirth;
  String? _gender;
  String? _bloodGroup;
  String? _fatherAliveStatus;
  int? _classId;
  StudentModel? _existing;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _allergiesPresent = false;
  bool _declarationAccepted = false;
  bool _active = true;
  int _activeStep = 0;
  String _selectedAdmissionType = 'New';
  int? _confirmedFamilyId;
  final Map<String, PlatformFile> _selectedDocuments = {};
  final Set<String> _notRequiredDocuments = {};
  String? _loadError;
  Future<File?>? _existingPhotoFuture;

  static const _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];
  static const _occupationOptions = [
    'Labour',
    'Government Employee',
    'Businessman',
    'Other',
  ];

  String get _returnRoute =>
      widget.fromAdministrator ? '/administrator' : '/students';

  @override
  void initState() {
    super.initState();
    _registrationDate = DateTime.now();
    _registrationDateController.text = _formatDate(_registrationDate!);
    final year = DateTime.now().year;
    _sessionController.text = '$year-${(year + 1).toString().substring(2)}';
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadForm());
  }

  Future<void> _loadForm() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    final provider = context.read<StudentProvider>();
    try {
      await provider.fetchSummary();
      if (provider.errorMessage != null) {
        throw StateError(provider.errorMessage!);
      }
      if (widget.isEdit) {
        final student = await provider.getStudentById(widget.studentId!);
        if (student == null) throw StateError('Student record was not found.');
        _existing = student;
        _loadStudent(student);
        if (widget.reopenAsReadmission) {
          _selectedAdmissionType = 'Re-admission';
          _active = true;
        }
      } else if (widget.inquiryId != null) {
        final rows = await TaskInquiryService().inquiries();
        final inquiry = rows
            .where((row) => row['id'] == widget.inquiryId)
            .firstOrNull;
        if (inquiry == null)
          throw StateError('Admission inquiry was not found.');
        if (inquiry['converted_student_id'] != null) {
          throw StateError('This inquiry has already been converted.');
        }
        _fullNameController.text = inquiry['student_name'] as String? ?? '';
        _fatherNameController.text = inquiry['father_name'] as String? ?? '';
        _mobileNoController.text = inquiry['phone'] as String? ?? '';
        _whatsappNoController.text = inquiry['whatsapp'] as String? ?? '';
        final classes = await ClassRepository().getAllClasses();
        final wanted = (inquiry['class_wanted'] as String? ?? '')
            .trim()
            .toLowerCase();
        final matched = classes
            .where(
              (c) =>
                  '${c.className}${c.section == null ? '' : ' (${c.section})'}'
                          .trim()
                          .toLowerCase() ==
                      wanted ||
                  c.className.trim().toLowerCase() == wanted,
            )
            .firstOrNull;
        _classId = matched?.id;
      }
    } catch (error) {
      _loadError = 'Could not load the requested data. Please try again.';
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _loadStudent(StudentModel student) {
    _admissionNoController.text = student.admissionNo ?? '';
    _registrationDate =
        DateTime.tryParse(student.admissionDate ?? '') ?? DateTime.now();
    _registrationDateController.text = _formatDate(_registrationDate!);
    _fullNameController.text = [
      student.firstName,
      student.lastName,
    ].where((part) => part?.trim().isNotEmpty == true).join(' ');
    _fatherNameController.text = student.fatherName ?? '';
    _dateOfBirth = DateTime.tryParse(student.dateOfBirth ?? '');
    _dobController.text = _dateOfBirth == null
        ? ''
        : _formatDate(_dateOfBirth!);
    _dobWordsController.text = student.dateOfBirthWords?.isNotEmpty == true
        ? student.dateOfBirthWords!
        : _dateOfBirth == null
        ? ''
        : _dateInWords(_dateOfBirth!);
    _formBController.text = student.formB ?? '';
    _castController.text = student.studentCast ?? '';
    _gender = student.gender;
    _religionController.text = student.religion ?? 'Islam';
    _nationalityController.text = student.nationality ?? 'Pakistani';
    _bloodGroup = student.bloodGroup;
    _classId = student.classId;
    _mobileNoController.text = student.mobileNo ?? '';
    _emailController.text = student.email ?? '';
    _whatsappNoController.text = student.whatsappNo ?? '';
    _guardianNameController.text = student.guardianName ?? '';
    _fatherAliveStatus = student.fatherAliveStatus;
    _fatherOccupationController.text = student.fatherOccupation ?? '';
    _fatherNicController.text = student.fatherNic ?? '';
    _motherNicController.text = student.motherNic ?? '';
    if (student.photoPath?.isNotEmpty == true) {
      _existingPhotoFuture = StudentDocumentService().resolve(
        student.photoPath!,
      );
    }
    _dependentsController.text = student.dependentsCount?.toString() ?? '';
    _presentAddressController.text =
        student.address ??
        [
          student.mohalla,
          student.village,
          student.postOffice,
          student.tehsil,
          student.district,
          student.zipCode,
        ].where((part) => part?.trim().isNotEmpty == true).join(', ');
    _sessionController.text = student.session ?? _sessionController.text;
    _classAppliedController.text = student.classAppliedFor ?? '';
    _motherNameController.text = student.motherName ?? '';
    _motherMobileController.text = student.motherMobile ?? '';
    _motherOccupationController.text = student.motherOccupation ?? '';
    _previousSchoolController.text = student.previousSchool ?? '';
    _previousClassController.text = student.previousClass ?? '';
    _slcController.text = student.schoolLeavingCertificate ?? '';
    _allergiesController.text = student.allergies ?? '';
    _medicalController.text = student.medicalConditions ?? '';
    _guardianRelationshipController.text = student.guardianRelationship ?? '';
    _active = student.status != 0;
    _selectedAdmissionType = student.admissionType ?? 'New';
    if (_classAppliedController.text.isEmpty)
      _classAppliedController.text = 'Existing admission';
  }

  @override
  void dispose() {
    for (final controller in [
      _admissionNoController,
      _registrationDateController,
      _fullNameController,
      _fatherNameController,
      _dobController,
      _dobWordsController,
      _formBController,
      _castController,
      _religionController,
      _nationalityController,
      _mobileNoController,
      _emailController,
      _whatsappNoController,
      _guardianNameController,
      _fatherOccupationController,
      _fatherNicController,
      _motherNicController,
      _dependentsController,
      _presentAddressController,
      _sessionController,
      _classAppliedController,
      _motherNameController,
      _motherMobileController,
      _motherOccupationController,
      _previousSchoolController,
      _previousClassController,
      _slcController,
      _allergiesController,
      _medicalController,
      _guardianRelationshipController,
      _declarationParentController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate({required bool birthDate}) async {
    final initial = birthDate ? _dateOfBirth : _registrationDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    setState(() {
      if (birthDate) {
        _dateOfBirth = date;
        _dobController.text = _formatDate(date);
        _dobWordsController.text = _dateInWords(date);
      } else {
        _registrationDate = date;
        _registrationDateController.text = _formatDate(date);
      }
    });
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  String? _validateIdentity(String? value) {
    if (value == null || value.isEmpty) return null;
    return RegExp(r'^\d{5}-\d{7}-\d$').hasMatch(value)
        ? null
        : 'Use the format 00000-0000000-0';
  }

  String? _validateMobile(String? value, {bool required = false}) {
    final digits = value?.trim() ?? '';
    if (digits.isEmpty) return required ? 'Required' : null;
    return RegExp(r'^\d{11}$').hasMatch(digits) ? null : 'Enter 11 digits';
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
        ? null
        : 'Enter a valid email address';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _activeStep = 0);
      return;
    }
    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Date of Birth is required')),
      );
      return;
    }
    if (_gender == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gender is required')));
      return;
    }
    if (_classId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Current Class is required')),
      );
      return;
    }
    if (!widget.isEdit &&
        (!_declarationAccepted ||
            _declarationParentController.text.trim().isEmpty)) {
      setState(() => _activeStep = 3);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Accept the declaration and enter parent name'),
        ),
      );
      return;
    }
    if (_admissionNoController.text.trim().isNotEmpty &&
        await _repository.admissionNoExists(
          _admissionNoController.text,
          excludingStudentId: _existing?.id,
        )) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Admission No already exists')),
      );
      return;
    }
    if (!widget.isEdit) {
      if (_selectedAdmissionType == 'Re-admission') {
        final oldRecord = await _repository.findReAdmissionRecord(
          name: _fullNameController.text.trim(),
          fatherName: _fatherNameController.text.trim(),
          dateOfBirth: _dateOfBirth!.toIso8601String().substring(0, 10),
          formB: _formBController.text,
        );
        if (oldRecord == null) {
          if (mounted)
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'No previous student record matched. Search and reopen the old record before re-admission.',
                ),
              ),
            );
          return;
        }
        if (!mounted) return;
        final reopen = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Re-admission found'),
            content: Text(
              'Reopen ${oldRecord['student_id'] ?? oldRecord['admission_no']} and keep its Student ID?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Reopen record'),
              ),
            ],
          ),
        );
        if (reopen == true && mounted) {
          context.go('/students/edit/${oldRecord['id']}?re_admit=1');
        }
        return;
      }
      final possible = await _repository.findAdmissionDuplicates(
        name: _fullNameController.text,
        fatherName: _fatherNameController.text,
        dateOfBirth: _dateOfBirth!.toIso8601String().substring(0, 10),
      );
      if (possible.isNotEmpty && mounted) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Possible duplicate student'),
            content: Text(
              'A student with the same name, father name and date of birth may already exist (${possible.first['student_id'] ?? possible.first['admission_no'] ?? 'record'}). Continue only if this is a different student.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Review'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Continue'),
              ),
            ],
          ),
        );
        if (proceed != true) return;
      }
      final matches = await FamilyRepository().suggest(
        fatherCnic: _fatherNicController.text,
        mobile: _mobileNoController.text,
      );
      if (matches.isNotEmpty && mounted) {
        final siblings = await FamilyRepository().siblings(
          matches.first['id'] as int,
        );
        final siblingText = siblings.isEmpty
            ? 'No siblings are linked yet.'
            : siblings
                  .map(
                    (s) =>
                        '${s['student_id'] ?? s['admission_no'] ?? s['id']} · ${s['class_name'] ?? '-'} ${s['section'] ?? ''} · ${(s['status'] as int? ?? 1) == 1 ? 'Active' : 'Inactive'}',
                  )
                  .join('\n');
        final selected = await showDialog<int?>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Existing family found'),
            content: Text(
              'A family profile ${matches.first['family_id']} matches the father CNIC or mobile.\n\nSiblings:\n$siblingText\n\nLink this student to this family?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, -1),
                child: const Text('Create new family'),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.pop(context, matches.first['id'] as int),
                child: const Text('Link family'),
              ),
            ],
          ),
        );
        if (selected == null) return;
        if (selected != -1) _confirmedFamilyId = selected;
      }
    }
    if (!mounted) return;

    setState(() => _isSaving = true);
    final now = DateTime.now().toIso8601String();
    final student = StudentModel(
      id: _existing?.id,
      studentId: _existing?.studentId,
      admissionNo: widget.isEdit ? _existing?.admissionNo : null,
      rollNo: _existing?.rollNo,
      firstName: _fullNameController.text.trim(),
      lastName: '',
      fatherName: _fatherNameController.text.trim(),
      motherName: _nullable(_motherNameController.text),
      gender: _gender,
      dateOfBirth: _dateOfBirth!.toIso8601String().split('T').first,
      dateOfBirthWords: _nullable(_dobWordsController.text),
      bloodGroup: _bloodGroup,
      email: _nullable(_emailController.text),
      mobileNo: _mobileNoController.text.trim(),
      formB: _nullable(_formBController.text),
      studentCast: _nullable(_castController.text),
      religion: _nullable(_religionController.text),
      nationality: _nullable(_nationalityController.text),
      whatsappNo: _nullable(_whatsappNoController.text),
      guardianName: _nullable(_guardianNameController.text),
      fatherAliveStatus: _fatherAliveStatus,
      fatherOccupation: _nullable(_fatherOccupationController.text),
      fatherNic: _nullable(_fatherNicController.text),
      motherNic: _nullable(_motherNicController.text),
      dependentsCount: int.tryParse(_dependentsController.text.trim()),
      mohalla: null,
      village: null,
      postOffice: null,
      tehsil: null,
      district: null,
      zipCode: null,
      address: _postalAddress(),
      classId: _classId,
      sectionId: _existing?.sectionId,
      parentId: _existing?.parentId,
      admissionDate: _registrationDate?.toIso8601String().split('T').first,
      feeStatus: _existing?.feeStatus ?? 'Unpaid',
      status: _active ? 1 : 0,
      createdAt: _existing?.createdAt ?? now,
      session: _sessionController.text.trim(),
      classAppliedFor: _nullable(_classAppliedController.text),
      admissionType: _selectedAdmissionType,
      fatherMobile: _mobileNoController.text.trim(),
      motherMobile: _nullable(_motherMobileController.text),
      motherOccupation: _nullable(_motherOccupationController.text),
      emergencyContact: null,
      permanentAddress: null,
      province: null,
      previousSchool: _nullable(_previousSchoolController.text),
      previousClass: _nullable(_previousClassController.text),
      schoolLeavingCertificate: _nullable(_slcController.text),
      allergies: _allergiesPresent
          ? _nullable(_allergiesController.text)
          : null,
      medicalConditions: _nullable(_medicalController.text),
      allergiesPresent: _allergiesPresent,
      guardianRelationship: _nullable(_guardianRelationshipController.text),
      photoPath: _existing?.photoPath,
    );

    final success = await context.read<StudentProvider>().saveStudent(
      student: student,
      guardianName: _nullable(_guardianNameController.text),
      fatherOccupation: _nullable(_fatherOccupationController.text),
      acceptedDeclaration: _declarationAccepted,
      declarationParentName: _declarationParentController.text.trim(),
      confirmedFamilyId: _confirmedFamilyId,
      isReAdmission: widget.reopenAsReadmission,
      isEdit: widget.isEdit,
      admissionInquiryId: widget.inquiryId,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    final provider = context.read<StudentProvider>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? widget.isEdit
                    ? 'Student updated successfully'
                    : 'Student added successfully'
              : provider.errorMessage ?? 'Failed to save student',
        ),
      ),
    );
    if (success) {
      final savedStudentId = context.read<StudentProvider>().lastSavedStudentId;
      if (savedStudentId != null) {
        for (final entry in _selectedDocuments.entries) {
          try {
            await StudentDocumentService().upload(
              studentId: savedStudentId,
              documentType: entry.key,
              file: entry.value,
            );
          } catch (_) {
            if (mounted)
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Student saved, but ${entry.key} could not be uploaded. You can add it later.',
                  ),
                ),
              );
          }
        }
        for (final type in _notRequiredDocuments) {
          await StudentDocumentService().setStatus(
            studentId: savedStudentId,
            documentType: type,
            status: 'Not Required',
          );
        }
      }
      if (!widget.isEdit && savedStudentId != null && mounted) {
        _existing = await context.read<StudentProvider>().getStudentById(
          savedStudentId,
        );
        if (!mounted) return;
        final nextAction = await showDialog<String>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Admission saved'),
            content: const Text('Print the A4 admission form now?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, 'later'),
                child: const Text('Later'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, 'download'),
                child: const Text('Download PDF'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, 'print'),
                child: const Text('Print'),
              ),
            ],
          ),
        );
        if (nextAction == 'print' && mounted) await _printAdmissionForm();
        if (nextAction == 'download' && mounted) await _downloadAdmissionForm();
      }
      if (!mounted) return;
      context.go(_returnRoute);
    }
  }

  void _continueStep() {
    if (_formKey.currentState?.validate() != true) return;
    if (_activeStep < 3) setState(() => _activeStep++);
  }

  String? _nullable(String value) => value.trim().isEmpty ? null : value.trim();

  Future<void> _pickDocument(String type) async {
    final result = await FilePicker.platform.pickFiles(
      type: type == 'Photo' ? FileType.image : FileType.custom,
      allowedExtensions: type == 'Photo'
          ? const ['jpg', 'jpeg', 'png']
          : const ['jpg', 'jpeg', 'png', 'pdf'],
      withData: false,
    );
    if (result == null || result.files.isEmpty || !mounted) return;
    final file = result.files.first;
    if (file.size > StudentDocumentService.maxBytes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File must be 10 MB or smaller')),
      );
      return;
    }
    setState(() => _selectedDocuments[type] = file);
  }

  Future<void> _printAdmissionForm() async {
    try {
      await PdfOutputService.preview(
        await _buildAdmissionPdf(),
        'Admission_Form.pdf',
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not print the admission form')),
      );
    }
  }

  Future<void> _downloadAdmissionForm() async {
    try {
      final result = await PdfOutputService.download(
        await _buildAdmissionPdf(),
        'Admission_Form.pdf',
      );
      if (!mounted) return;
      if (result == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('PDF download cancelled')));
      } else {
        PdfOutputService.showSavedSnackBar(context, result);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not download the admission PDF')),
      );
    }
  }

  Future<Uint8List> _buildAdmissionPdf() async {
    final settings = context.read<SchoolSettingsProvider>();
    final selectedClass = context
        .read<StudentProvider>()
        .classes
        .where((item) => item.id == _classId)
        .firstOrNull;
    final age = _dateOfBirth == null
        ? ''
        : '${DateTime.now().year - _dateOfBirth!.year - ((DateTime.now().month < _dateOfBirth!.month || (DateTime.now().month == _dateOfBirth!.month && DateTime.now().day < _dateOfBirth!.day)) ? 1 : 0)} years';
    return AdmissionFormPdfService.generate(
      values: {
        'Student ID': _existing?.studentId ?? 'Assigned on save',
        'Admission No': _existing?.admissionNo ?? 'Assigned on save',
        'Admission Date': _registrationDate == null
            ? ''
            : _formatDate(_registrationDate!),
        'Session': _sessionController.text.trim(),
        'Student Name': _fullNameController.text.trim(),
        'Date of Birth': _dateOfBirth == null ? '' : _formatDate(_dateOfBirth!),
        'Age': age,
        'Date of Birth (in words)': _dobWordsController.text.trim(),
        'Student Form-B': _formBController.text.trim(),
        'Cast': _castController.text.trim(),
        'Gender': _gender ?? '',
        'Religion': _religionController.text.trim(),
        'Nationality': _nationalityController.text.trim(),
        'Blood Group': _bloodGroup ?? '',
        'Current Class': selectedClass == null
            ? ''
            : '${selectedClass.className}${selectedClass.section?.isNotEmpty == true ? ' (${selectedClass.section})' : ''}',
        'Class Applied For': _classAppliedController.text.trim(),
        'Status': _active ? 'Active' : 'Inactive',
        'Admission Type': _selectedAdmissionType,
        'Email Address': _emailController.text.trim(),
        'WhatsApp No': _whatsappNoController.text.trim(),
        'Father Name': _fatherNameController.text.trim(),
        'Father Mobile': _mobileNoController.text.trim(),
        'Father Occupation': _fatherOccupationController.text.trim(),
        'Father NIC': _fatherNicController.text.trim(),
        'Father Status': _fatherAliveStatus ?? '',
        'Mother Name': _motherNameController.text.trim(),
        'Mother Mobile': _motherMobileController.text.trim(),
        'Mother Occupation': _motherOccupationController.text.trim(),
        'Mother NIC': _motherNicController.text.trim(),
        'Guardian Name': _guardianNameController.text.trim(),
        'Guardian Relationship': _guardianRelationshipController.text.trim(),
        'No. of Dependents': _dependentsController.text.trim(),
        'Present Address': _postalAddress() ?? '',
        'Previous School': _previousSchoolController.text.trim(),
        'Previous Class': _previousClassController.text.trim(),
        'School Leaving Certificate': _slcController.text.trim(),
        'Allergies': _allergiesPresent
            ? _allergiesController.text.trim()
            : 'No',
        'Medical Conditions': _medicalController.text.trim(),
        for (final type in const [
          'B-Form/DOB copy',
          'Father CNIC',
          'Previous Result Card',
          'School Leaving Certificate',
          'Signed Declaration',
        ])
          'Document - $type': _selectedDocuments.containsKey(type)
              ? 'Uploaded: ${_selectedDocuments[type]!.name}'
              : _notRequiredDocuments.contains(type)
              ? 'Not Required'
              : 'Pending',
        'Declaration Accepted': _declarationAccepted ? 'Yes' : 'No',
        'Declaration Parent': _declarationParentController.text.trim(),
        'Declaration Date': DateFormat('dd MMMM yyyy').format(DateTime.now()),
      },
      sections: {
        'Student Profile': [
          'Student ID',
          'Admission No',
          'Admission Date',
          'Session',
          'Student Name',
          'Date of Birth',
          'Age',
          'Date of Birth (in words)',
          'Student Form-B',
          'Cast',
          'Gender',
          'Religion',
          'Nationality',
          'Blood Group',
          'Current Class',
          'Class Applied For',
          'Status',
          'Admission Type',
          'Email Address',
          'WhatsApp No',
        ],
        'Parents and Guardian': [
          'Father Name',
          'Father Mobile',
          'Father Occupation',
          'Father NIC',
          'Father Status',
          'Mother Name',
          'Mother Mobile',
          'Mother Occupation',
          'Mother NIC',
          'Guardian Name',
          'Guardian Relationship',
          'No. of Dependents',
        ],
        'Present Address and Academic History': [
          'Present Address',
          'Previous School',
          'Previous Class',
          'School Leaving Certificate',
        ],
        'Health and Documents': [
          'Allergies',
          'Medical Conditions',
          'Document - B-Form/DOB copy',
          'Document - Father CNIC',
          'Document - Previous Result Card',
          'Document - School Leaving Certificate',
          'Document - Signed Declaration',
        ],
        'Declaration Details': [
          'Declaration Accepted',
          'Declaration Parent',
          'Declaration Date',
        ],
      },
      studentPhotoBytes: await _studentPhotoBytes(),
      logoBytes: settings.schoolLogoBytes,
      schoolName: settings.documentSchoolName,
      schoolAddress: settings.schoolAddress,
    );
  }

  Future<Uint8List?> _studentPhotoBytes() async {
    final selectedPhoto = _selectedDocuments['Photo'];
    if (selectedPhoto?.path != null) {
      return File(selectedPhoto!.path!).readAsBytes();
    }
    final photoPath = _existing?.photoPath;
    if (photoPath == null) return null;
    final photo = await StudentDocumentService().resolve(photoPath);
    return photo?.readAsBytes();
  }

  String? _postalAddress() {
    return _nullable(_presentAddressController.text);
  }

  String _formatDate(DateTime date) => DateFormat('dd MMMM yyyy').format(date);

  String _dateInWords(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    const ordinals = [
      '',
      'First',
      'Second',
      'Third',
      'Fourth',
      'Fifth',
      'Sixth',
      'Seventh',
      'Eighth',
      'Ninth',
      'Tenth',
      'Eleventh',
      'Twelfth',
      'Thirteenth',
      'Fourteenth',
      'Fifteenth',
      'Sixteenth',
      'Seventeenth',
      'Eighteenth',
      'Nineteenth',
      'Twentieth',
      'Twenty First',
      'Twenty Second',
      'Twenty Third',
      'Twenty Fourth',
      'Twenty Fifth',
      'Twenty Sixth',
      'Twenty Seventh',
      'Twenty Eighth',
      'Twenty Ninth',
      'Thirtieth',
      'Thirty First',
    ];
    return '${ordinals[date.day]} ${months[date.month - 1]} ${_numberWords(date.year)}';
  }

  String _numberWords(int number) {
    const small = [
      'Zero',
      'One',
      'Two',
      'Three',
      'Four',
      'Five',
      'Six',
      'Seven',
      'Eight',
      'Nine',
      'Ten',
      'Eleven',
      'Twelve',
      'Thirteen',
      'Fourteen',
      'Fifteen',
      'Sixteen',
      'Seventeen',
      'Eighteen',
      'Nineteen',
    ];
    const tens = [
      '',
      '',
      'Twenty',
      'Thirty',
      'Forty',
      'Fifty',
      'Sixty',
      'Seventy',
      'Eighty',
      'Ninety',
    ];
    if (number < 20) return small[number];
    if (number < 100) {
      final remainder = number % 10;
      return '${tens[number ~/ 10]}${remainder == 0 ? '' : ' ${small[remainder]}'}';
    }
    if (number < 1000) {
      final remainder = number % 100;
      return '${small[number ~/ 100]} Hundred${remainder == 0 ? '' : ' ${_numberWords(remainder)}'}';
    }
    if (number < 1000000) {
      final remainder = number % 1000;
      return '${_numberWords(number ~/ 1000)} Thousand${remainder == 0 ? '' : ' ${_numberWords(remainder)}'}';
    }
    return number.toString();
  }

  TextInputFormatter _identityFormatter() =>
      TextInputFormatter.withFunction((oldValue, newValue) {
        final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
        final limited = digits.length > 13 ? digits.substring(0, 13) : digits;
        final first = limited.length > 5 ? limited.substring(0, 5) : limited;
        final second = limited.length > 5
            ? limited.substring(5, limited.length > 12 ? 12 : limited.length)
            : '';
        final last = limited.length > 12 ? limited.substring(12) : '';
        final formatted = [
          first,
          second,
          last,
        ].where((part) => part.isNotEmpty).join('-');
        return TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
        );
      });

  Widget _textField(
    String label,
    TextEditingController controller, {
    bool required = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixText: required ? '*' : null,
      ),
      validator: validator ?? (required ? _required : null),
    );
  }

  Widget _occupationField(
    String label,
    TextEditingController controller, {
    bool includeAbroad = false,
  }) {
    final options = [..._occupationOptions];
    if (includeAbroad) options.add('Abroad');
    final current = controller.text.trim();
    if (current.isNotEmpty && !options.contains(current)) options.add(current);
    return DropdownButtonFormField<String>(
      value: current.isEmpty ? null : current,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: options
          .map((value) => DropdownMenuItem(value: value, child: Text(value)))
          .toList(),
      onChanged: (value) => controller.text = value ?? '',
    );
  }

  Widget _dateField(
    String label,
    TextEditingController controller, {
    required bool birthDate,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: () => _pickDate(birthDate: birthDate),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixIcon: const Icon(Icons.calendar_today),
      ),
      validator: birthDate
          ? (_) => _dateOfBirth == null ? 'Required' : null
          : null,
    );
  }

  Widget _section(String title, List<Widget> fields) {
    final icon = switch (title) {
      'Student Profile' => Icons.badge_outlined,
      'Parents' => Icons.family_restroom_outlined,
      'Address' => Icons.location_on_outlined,
      'Academic' => Icons.menu_book_outlined,
      'Student Documents' => Icons.folder_open_outlined,
      'Health' => Icons.health_and_safety_outlined,
      'Declaration' => Icons.fact_check_outlined,
      _ => Icons.article_outlined,
    };
    return Card(
      margin: const EdgeInsets.only(bottom: AppTokens.space16),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = AppTokens.space12;
                final twoColumns = constraints.maxWidth >= 700;
                final inputWidth = twoColumns
                    ? (constraints.maxWidth - gap) / 2
                    : constraints.maxWidth;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: fields.map((field) {
                    final isInput =
                        field is TextFormField ||
                        field is DropdownButtonFormField ||
                        field is InputDecorator;
                    return SizedBox(
                      width: isInput ? inputWidth : constraints.maxWidth,
                      child: field,
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _studentPhotoField() {
    final selected = _selectedDocuments['Photo'];
    Widget image = const Icon(Icons.person_outline_rounded, size: 44);
    if (selected?.path != null) {
      image = Image.file(File(selected!.path!), fit: BoxFit.cover);
    } else if (_existingPhotoFuture != null) {
      image = FutureBuilder<File?>(
        future: _existingPhotoFuture,
        builder: (context, snapshot) {
          final file = snapshot.data;
          return file == null
              ? const Icon(Icons.person_outline_rounded, size: 44)
              : Image.file(file, fit: BoxFit.cover);
        },
      );
    }
    return Row(
      children: [
        ClipOval(
          child: SizedBox.square(
            dimension: 76,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              child: image,
            ),
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Student Photo'),
              Text(
                selected?.name ??
                    (_existing?.photoPath == null
                        ? 'No photo selected'
                        : 'Current photo'),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => _pickDocument('Photo'),
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const Text('Choose'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final classes = context.watch<StudentProvider>().classes;
    final classIds = classes.map((item) => item.id).whereType<int>().toList();
    const stepTitles = [
      'Student details',
      'Parents and family',
      'Address and academics',
      'Health, documents and declaration',
    ];
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.isEdit ? 'Edit Student' : 'Add Student'),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_loadError!),
              const SizedBox(height: AppTokens.space12),
              ElevatedButton(onPressed: _loadForm, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Student' : 'Add Student'),
        leading: BackButton(onPressed: () => context.go(_returnRoute)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.space16),
          children: [
            Text(
              'Step ${_activeStep + 1} of 4 · ${stepTitles[_activeStep]}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppTokens.space8),
            LinearProgressIndicator(
              value: (_activeStep + 1) / stepTitles.length,
            ),
            const SizedBox(height: AppTokens.space12),
            if (_activeStep == 0)
              _section('Student Profile', [
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Student ID / Admission No (auto generated)',
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    widget.isEdit
                        ? '${_existing?.studentId ?? '-'} / ${_existing?.admissionNo ?? '-'}'
                        : 'Example: 001-IESZM-${DateTime.now().year}',
                  ),
                ),
                _studentPhotoField(),
                _dateField(
                  'Admission Date *',
                  _registrationDateController,
                  birthDate: false,
                ),
                _textField('Full Name', _fullNameController, required: true),
                _dateField('Date of Birth', _dobController, birthDate: true),
                if (_dateOfBirth != null)
                  Text(
                    'Age: ${DateTime.now().year - _dateOfBirth!.year - ((DateTime.now().month < _dateOfBirth!.month || (DateTime.now().month == _dateOfBirth!.month && DateTime.now().day < _dateOfBirth!.day)) ? 1 : 0)} years (calculated)',
                  ),
                _textField('Date of Birth (in Word)', _dobWordsController),
                _textField(
                  'Student Form-B',
                  _formBController,
                  inputFormatters: [_identityFormatter()],
                  validator: _validateIdentity,
                ),
                _textField('Cast', _castController),
                DropdownButtonFormField<String>(
                  value: _gender,
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    border: OutlineInputBorder(),
                  ),
                  items: const ['Male', 'Female']
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _gender = value),
                  validator: (value) => value == null ? 'Required' : null,
                ),
                _textField('Religion', _religionController),
                _textField('Nationality', _nationalityController),
                DropdownButtonFormField<String>(
                  value: _bloodGroup,
                  decoration: const InputDecoration(
                    labelText: 'Blood Group',
                    border: OutlineInputBorder(),
                  ),
                  items: _bloodGroups
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _bloodGroup = value),
                ),
                DropdownButtonFormField<int>(
                  value: classIds.contains(_classId) ? _classId : null,
                  decoration: const InputDecoration(
                    labelText: 'Current Class',
                    border: OutlineInputBorder(),
                  ),
                  items: classes
                      .where((item) => item.id != null)
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(
                            item.section?.isNotEmpty == true
                                ? '${item.className} (${item.section})'
                                : item.className,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _classId = value),
                  validator: (value) => value == null ? 'Required' : null,
                ),
                _textField(
                  'Class Applied For *',
                  _classAppliedController,
                  required: !widget.isEdit,
                ),
                _textField(
                  'Session *',
                  _sessionController,
                  required: !widget.isEdit,
                ),
                DropdownButtonFormField<bool>(
                  value: _active,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    DropdownMenuItem(value: true, child: Text('Active')),
                    DropdownMenuItem(value: false, child: Text('Inactive')),
                  ],
                  onChanged: (value) => setState(() => _active = value ?? true),
                ),
                _textField(
                  'Father Mobile *',
                  _mobileNoController,
                  required: !widget.isEdit,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11),
                  ],
                  validator: (value) =>
                      _validateMobile(value, required: !widget.isEdit),
                ),
                _textField(
                  'Email Address',
                  _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                ),
                _textField(
                  'WhatsApp No',
                  _whatsappNoController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11),
                  ],
                  validator: _validateMobile,
                ),
              ]),
            if (_activeStep == 1)
              _section('Parents', [
                _textField(
                  'Father Name *',
                  _fatherNameController,
                  required: !widget.isEdit,
                ),
                _textField(
                  'Mother Name *',
                  _motherNameController,
                  required: !widget.isEdit,
                ),
                _textField(
                  'Mother Mobile (recommended)',
                  _motherMobileController,
                  keyboardType: TextInputType.phone,
                  validator: _validateMobile,
                ),
                _occupationField(
                  'Mother Occupation',
                  _motherOccupationController,
                ),
                _textField(
                  'Guardian Name (if applicable)',
                  _guardianNameController,
                ),
                _textField(
                  'Guardian Relationship',
                  _guardianRelationshipController,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Alive or Dead'),
                    RadioListTile<String>(
                      title: const Text('Alive'),
                      value: 'Alive',
                      groupValue: _fatherAliveStatus,
                      onChanged: (value) =>
                          setState(() => _fatherAliveStatus = value),
                      contentPadding: EdgeInsets.zero,
                    ),
                    RadioListTile<String>(
                      title: const Text('Dead'),
                      value: 'Dead',
                      groupValue: _fatherAliveStatus,
                      onChanged: (value) =>
                          setState(() => _fatherAliveStatus = value),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
                _occupationField(
                  'Father Occupation',
                  _fatherOccupationController,
                  includeAbroad: true,
                ),
                _textField(
                  'Father NIC',
                  _fatherNicController,
                  inputFormatters: [_identityFormatter()],
                  validator: _validateIdentity,
                ),
                _textField(
                  'Mother SNIC',
                  _motherNicController,
                  inputFormatters: [_identityFormatter()],
                  validator: _validateIdentity,
                ),
                _textField(
                  'No dependents',
                  _dependentsController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ]),
            if (_activeStep == 2) ...[
              _section('Address', [
                _textField(
                  'Present Address *',
                  _presentAddressController,
                  required: !widget.isEdit,
                ),
              ]),
              _section('Academic', [
                _textField('Previous School', _previousSchoolController),
                _textField('Previous Class', _previousClassController),
                Container(
                  padding: const EdgeInsets.all(12),
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: const Text(
                    'Important: verify and collect the School Leaving Certificate when applicable.',
                  ),
                ),
                _textField(
                  'School Leaving Certificate details',
                  _slcController,
                ),
                DropdownButtonFormField<String>(
                  value: _selectedAdmissionType,
                  decoration: const InputDecoration(
                    labelText: 'Admission Type',
                  ),
                  items:
                      const [
                            'New',
                            'Transfer',
                            'Re-admission',
                            'Old Admission',
                            'Withdraw',
                          ]
                          .map(
                            (v) => DropdownMenuItem(value: v, child: Text(v)),
                          )
                          .toList(),
                  onChanged: (v) =>
                      setState(() => _selectedAdmissionType = v ?? 'New'),
                ),
              ]),
            ],
            if (_activeStep == 3) ...[
              _section('Student Documents', [
                for (final type in const [
                  'B-Form/DOB copy',
                  'Father CNIC',
                  'Previous Result Card',
                  'School Leaving Certificate',
                  'Signed Declaration',
                ])
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$type\n${_selectedDocuments[type]?.name ?? (_notRequiredDocuments.contains(type) ? 'Not Required' : 'Pending')}',
                        ),
                      ),
                      IconButton(
                        tooltip: 'Upload JPG, PNG or PDF (max 10 MB)',
                        onPressed: () => _pickDocument(type),
                        icon: const Icon(Icons.upload_file),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          _notRequiredDocuments.add(type);
                          _selectedDocuments.remove(type);
                        }),
                        child: const Text('Not required'),
                      ),
                    ],
                  ),
              ]),
              _section('Health', [
                DropdownButtonFormField<bool>(
                  value: _allergiesPresent,
                  decoration: const InputDecoration(labelText: 'Allergies?'),
                  items: const [
                    DropdownMenuItem(value: false, child: Text('No')),
                    DropdownMenuItem(value: true, child: Text('Yes')),
                  ],
                  onChanged: (v) =>
                      setState(() => _allergiesPresent = v ?? false),
                ),
                if (_allergiesPresent)
                  _textField(
                    'Allergy details *',
                    _allergiesController,
                    required: true,
                  ),
                _textField('Medical Conditions', _medicalController),
              ]),
              _section('Declaration', [
                const Text(AdmissionRepository.declarationText),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Accepted *'),
                  value: _declarationAccepted,
                  onChanged: (v) =>
                      setState(() => _declarationAccepted = v ?? false),
                ),
                _textField(
                  'Parent name *',
                  _declarationParentController,
                  required: !widget.isEdit,
                ),
                Text(
                  'Date: ${DateFormat('dd MMMM yyyy').format(DateTime.now())}',
                ),
                OutlinedButton.icon(
                  onPressed: _printAdmissionForm,
                  icon: const Icon(Icons.print),
                  label: const Text('Print A4 Admission Form'),
                ),
                OutlinedButton.icon(
                  onPressed: _downloadAdmissionForm,
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('Download PDF'),
                ),
              ]),
            ],
            const SizedBox(height: AppTokens.space8),
            Row(
              children: [
                if (_activeStep > 0)
                  OutlinedButton(
                    onPressed: _isSaving
                        ? null
                        : () => setState(() => _activeStep--),
                    child: const Text('Back'),
                  ),
                const Spacer(),
                if (_activeStep < 3)
                  ElevatedButton(
                    onPressed: _continueStep,
                    child: const Text('Continue'),
                  )
                else
                  SizedBox(
                    height: AppTokens.fullWidthButtonHeight,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _submit,
                      child: _isSaving
                          ? const CircularProgressIndicator()
                          : Text(
                              widget.isEdit
                                  ? 'Update Student'
                                  : 'Save Admission',
                            ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
