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

class StudentFormScreen extends StatefulWidget {
  final int? studentId;
  final bool fromAdministrator;
  final int? inquiryId;

  const StudentFormScreen({
    super.key,
    this.studentId,
    this.fromAdministrator = false,
    this.inquiryId,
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
  final _religionController = TextEditingController();
  final _nationalityController = TextEditingController();
  final _mobileNoController = TextEditingController();
  final _emailController = TextEditingController();
  final _whatsappNoController = TextEditingController();
  final _guardianNameController = TextEditingController();
  final _fatherOccupationController = TextEditingController();
  final _fatherNicController = TextEditingController();
  final _dependentsController = TextEditingController();
  final _mohallaController = TextEditingController();
  final _villageController = TextEditingController();
  final _postOfficeController = TextEditingController();
  final _tehsilController = TextEditingController();
  final _districtController = TextEditingController();
  final _zipCodeController = TextEditingController();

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
  String? _loadError;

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

  String get _returnRoute =>
      widget.fromAdministrator ? '/administrator' : '/students';

  @override
  void initState() {
    super.initState();
    _registrationDate = DateTime.now();
    _registrationDateController.text = _formatDate(_registrationDate!);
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
    _religionController.text = student.religion ?? '';
    _nationalityController.text = student.nationality ?? '';
    _bloodGroup = student.bloodGroup;
    _classId = student.classId;
    _mobileNoController.text = student.mobileNo ?? '';
    _emailController.text = student.email ?? '';
    _whatsappNoController.text = student.whatsappNo ?? '';
    _guardianNameController.text = student.guardianName ?? '';
    _fatherAliveStatus = student.fatherAliveStatus;
    _fatherOccupationController.text = student.fatherOccupation ?? '';
    _fatherNicController.text = student.fatherNic ?? '';
    _dependentsController.text = student.dependentsCount?.toString() ?? '';
    _mohallaController.text = student.mohalla ?? '';
    _villageController.text = student.village ?? '';
    _postOfficeController.text = student.postOffice ?? '';
    _tehsilController.text = student.tehsil ?? '';
    _districtController.text = student.district ?? '';
    _zipCodeController.text = student.zipCode ?? '';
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
      _dependentsController,
      _mohallaController,
      _villageController,
      _postOfficeController,
      _tehsilController,
      _districtController,
      _zipCodeController,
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
    if (!_formKey.currentState!.validate()) return;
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
    if (await _repository.admissionNoExists(
      _admissionNoController.text,
      excludingStudentId: _existing?.id,
    )) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Admission No already exists')),
      );
      return;
    }
    if (!mounted) return;

    setState(() => _isSaving = true);
    final now = DateTime.now().toIso8601String();
    final student = StudentModel(
      id: _existing?.id,
      studentId:
          _existing?.studentId ??
          'STD-${DateTime.now().millisecondsSinceEpoch}',
      admissionNo: _admissionNoController.text.trim(),
      rollNo: _existing?.rollNo,
      firstName: _fullNameController.text.trim(),
      lastName: '',
      fatherName: _fatherNameController.text.trim(),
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
      dependentsCount: int.tryParse(_dependentsController.text.trim()),
      mohalla: _nullable(_mohallaController.text),
      village: _nullable(_villageController.text),
      postOffice: _nullable(_postOfficeController.text),
      tehsil: _nullable(_tehsilController.text),
      district: _nullable(_districtController.text),
      zipCode: _nullable(_zipCodeController.text),
      address: _postalAddress(),
      classId: _classId,
      sectionId: _existing?.sectionId,
      parentId: _existing?.parentId,
      admissionDate: _registrationDate?.toIso8601String().split('T').first,
      feeStatus: _existing?.feeStatus ?? 'Unpaid',
      status: _existing?.status ?? 1,
      createdAt: _existing?.createdAt ?? now,
    );

    final success = await context.read<StudentProvider>().saveStudent(
      student: student,
      guardianName: _nullable(_guardianNameController.text),
      fatherOccupation: _nullable(_fatherOccupationController.text),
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
    if (success) context.go(_returnRoute);
  }

  String? _nullable(String value) => value.trim().isEmpty ? null : value.trim();

  String? _postalAddress() {
    final parts = [
      _mohallaController.text,
      _villageController.text,
      _postOfficeController.text,
      _tehsilController.text,
      _districtController.text,
      _zipCodeController.text,
    ].map((value) => value.trim()).where((value) => value.isNotEmpty).toList();
    return parts.isEmpty ? null : parts.join(', ');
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
    return Card(
      margin: const EdgeInsets.only(bottom: AppTokens.space16),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppTokens.space16),
            ...fields.map(
              (field) => Padding(
                padding: const EdgeInsets.only(bottom: AppTokens.space12),
                child: field,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final classes = context.watch<StudentProvider>().classes;
    final classIds = classes.map((item) => item.id).whereType<int>().toList();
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
            _section('Student Profile', [
              _textField(
                'Admission No',
                _admissionNoController,
                required: true,
              ),
              _dateField(
                'Date of Registration',
                _registrationDateController,
                birthDate: false,
              ),
              _textField('Full Name', _fullNameController, required: true),
              _textField('Father Name', _fatherNameController, required: true),
              _dateField('Date of Birth', _dobController, birthDate: true),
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
                'Mobile No',
                _mobileNoController,
                required: true,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
                validator: (value) => _validateMobile(value, required: true),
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
            _section('Family Details', [
              _textField(
                'Name of Father / Guardian / Spouse',
                _guardianNameController,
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
              _textField('Father Occupation', _fatherOccupationController),
              _textField(
                'Father NIC',
                _fatherNicController,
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
            _section('Postal Address', [
              _textField('Mohalla', _mohallaController),
              _textField('Village', _villageController),
              _textField('Post Office', _postOfficeController),
              _textField('Tehsil', _tehsilController),
              _textField('District', _districtController),
              _textField('Zip Code', _zipCodeController),
            ]),
            const SizedBox(height: AppTokens.space8),
            SizedBox(
              height: AppTokens.fullWidthButtonHeight,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const CircularProgressIndicator()
                    : Text(widget.isEdit ? 'Update Student' : 'Add Student'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
