import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';

import '../../models/class_model.dart';
import '../../models/student_model.dart';
import '../../providers/providers.dart';
import '../../repositories/class_repository.dart';
import '../../repositories/student_repository.dart';
import '../../services/certificate_pdf_service.dart';
import '../../services/pdf_output_service.dart';
import '../../themes/app_colors.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class CertificateScreen extends StatefulWidget {
  final CertificateType type;

  const CertificateScreen({super.key, required this.type});

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final _studentRepository = StudentRepository();
  List<ClassModel> _classes = [];
  List<StudentModel> _classStudents = [];
  int? _selectedClassId;
  StudentModel? _selectedStudent;
  int _studentLoadGeneration = 0;
  bool _isLoadingStudents = false;
  bool _isGenerating = false;

  bool get _isBirth => widget.type == CertificateType.birth;
  bool get _isCharacter => widget.type == CertificateType.character;
  bool get _isStudentCertificate => _isBirth || _isCharacter;
  String get _certificateTitle => switch (widget.type) {
    CertificateType.birth => 'Birth Certificate',
    CertificateType.character => 'Character Certificate',
    CertificateType.experience => 'Experience Certificate',
  };

  List<({String key, String label})> get _fields => _isStudentCertificate
      ? const []
      : const [
          (key: 'certificateNo', label: 'Certificate No'),
          (key: 'dateOfIssue', label: 'Date of Issue'),
          (key: 'name', label: 'Name'),
          (key: 'parentName', label: 'S/o, D/o, W/o'),
          (key: 'cnic', label: 'CNIC No'),
          (key: 'designation', label: 'Designation / Subject'),
          (key: 'joiningDate', label: 'Date of Joining'),
          (key: 'lastWorkingDate', label: 'Last Working Date'),
          (key: 'totalExperience', label: 'Total Experience'),
          (key: 'reasonLeaving', label: 'Reason of Leaving'),
        ];

  @override
  void initState() {
    super.initState();
    for (final field in _fields) {
      _controllers[field.key] = TextEditingController(
        text: field.key == 'dateOfIssue' ? _formatDate(DateTime.now()) : '',
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SchoolSettingsProvider>().loadSettings();
      if (_isStudentCertificate) _loadClasses();
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  Map<String, String> get _values => {
    if (_isStudentCertificate && _selectedStudent != null) ..._studentValues,
    if (!_isStudentCertificate)
      for (final entry in _controllers.entries)
        entry.key: entry.value.text.trim(),
  };

  Map<String, String> get _studentValues {
    final student = _selectedStudent!;
    final birthDate = student.dateOfBirth?.trim() ?? '';
    final parsedBirthDate = DateTime.tryParse(birthDate);
    return {
      'studentName': [
        student.firstName,
        if (student.lastName?.trim().isNotEmpty == true)
          student.lastName!.trim(),
      ].join(' '),
      'fatherName': student.fatherName?.trim() ?? '',
      'dobFigures': parsedBirthDate == null
          ? birthDate
          : _formatDate(parsedBirthDate),
      'dobWords': student.dateOfBirthWords?.trim() ?? '',
      'dateOfIssue': _formatDate(DateTime.now()),
      'gender': student.gender?.trim() ?? '',
    };
  }

  Future<void> _loadClasses() async {
    try {
      final classes = await ClassRepository().getAllClasses();
      if (!mounted) return;
      setState(() => _classes = classes);
    } catch (error) {
      debugPrint('Could not load certificate classes: $error');
      _showLoadError('classes', error);
    }
  }

  Future<void> _loadStudentsForClass(int? classId) async {
    final loadGeneration = ++_studentLoadGeneration;
    setState(() {
      _selectedClassId = classId;
      _selectedStudent = null;
      _classStudents = [];
      _isLoadingStudents = classId != null;
    });
    if (classId == null) return;

    try {
      final count = await _studentRepository.getStudentCount(
        classId: classId,
        status: 1,
      );
      final students = count == 0
          ? <StudentModel>[]
          : await _studentRepository.getStudentsPage(
              classId: classId,
              status: 1,
              limit: count,
            );
      students.sort(
        (a, b) => _studentName(
          a,
        ).toLowerCase().compareTo(_studentName(b).toLowerCase()),
      );
      if (!mounted || loadGeneration != _studentLoadGeneration) return;
      setState(() {
        _classStudents = students;
        _isLoadingStudents = false;
      });
    } catch (error) {
      if (!mounted || loadGeneration != _studentLoadGeneration) return;
      setState(() => _isLoadingStudents = false);
      _showLoadError('students', error);
    }
  }

  String _studentName(StudentModel student) {
    final lastName = student.lastName?.trim() ?? '';
    return lastName.isEmpty
        ? student.firstName.trim()
        : '${student.firstName.trim()} $lastName';
  }

  void _showLoadError(String data, Object error) {
    if (!mounted) return;
    debugPrint('Certificate $data loading error: $error');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not load $data. Please try again.')),
    );
  }

  Widget _studentSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<int>(
          initialValue: _selectedClassId,
          decoration: const InputDecoration(
            labelText: 'Filter by class',
            border: OutlineInputBorder(),
          ),
          items: _classes
              .where((classModel) => classModel.id != null)
              .map(
                (classModel) => DropdownMenuItem(
                  value: classModel.id!,
                  child: Text(
                    classModel.section?.isNotEmpty == true
                        ? '${classModel.className} (${classModel.section})'
                        : classModel.className,
                  ),
                ),
              )
              .toList(),
          onChanged: _isGenerating ? null : _loadStudentsForClass,
          validator: (value) => value == null ? 'Select a class first' : null,
        ),
        const SizedBox(height: AppSpacing.md),
        if (_selectedClassId != null)
          if (_isLoadingStudents)
            const LinearProgressIndicator()
          else if (_classStudents.isEmpty)
            const Text('No active students found in this class.')
          else
            Autocomplete<StudentModel>(
              key: ValueKey(_selectedClassId),
              displayStringForOption: _studentName,
              optionsBuilder: (textEditingValue) {
                final query = textEditingValue.text.trim().toLowerCase();
                if (query.isEmpty) return _classStudents;
                return _classStudents.where((student) {
                  final name = _studentName(student).toLowerCase();
                  final admissionNo = student.admissionNo?.toLowerCase() ?? '';
                  return name.contains(query) || admissionNo.contains(query);
                });
              },
              onSelected: (student) {
                setState(() => _selectedStudent = student);
              },
              fieldViewBuilder:
                  (context, textController, focusNode, onFieldSubmitted) {
                    return TextFormField(
                      controller: textController,
                      focusNode: focusNode,
                      decoration: const InputDecoration(
                        labelText: 'Select student',
                        hintText: 'Type a name or admission number',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.search),
                      ),
                      validator: (_) => _selectedStudent == null
                          ? 'Select a student from this class'
                          : null,
                      onChanged: (_) {
                        if (_selectedStudent != null) {
                          setState(() => _selectedStudent = null);
                        }
                      },
                      onFieldSubmitted: (_) => onFieldSubmitted(),
                    );
                  },
            ),
      ],
    );
  }

  Future<void> _handlePdfAction({required bool download}) async {
    if (!_formKey.currentState!.validate()) return;
    if (_isStudentCertificate && _selectedStudent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select a student from the selected class.'),
        ),
      );
      return;
    }

    setState(() => _isGenerating = true);
    try {
      final settings = context.read<SchoolSettingsProvider>();
      final values = _values..['schoolName'] = settings.schoolName;
      final logoBytes =
          settings.schoolLogoBytes ??
          (await rootBundle.load(
            'assets/images/logo.png',
          )).buffer.asUint8List();
      final bytes = await CertificatePdfService.generate(
        type: widget.type,
        values: values,
        schoolName: settings.documentSchoolName,
        schoolAddress: settings.schoolAddress,
        logoBytes: logoBytes,
      );
      final fileName = switch (widget.type) {
        CertificateType.birth => 'Birth_Certificate.pdf',
        CertificateType.character => 'Character_Certificate.pdf',
        CertificateType.experience => 'Experience_Certificate.pdf',
      };
      if (download) {
        final result = await PdfOutputService.download(bytes, fileName);
        if (!mounted) return;
        if (result == null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Download cancelled')));
        } else {
          PdfOutputService.showSavedSnackBar(context, result);
        }
      } else {
        await PdfOutputService.preview(
          bytes,
          fileName,
          format: PdfPageFormat.a4.landscape,
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not ${download ? 'download' : 'print'} certificate. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SchoolSettingsProvider>();
    return Scaffold(
      appBar: CustomAppBar(title: _certificateTitle),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: _certificateTitle,
              subtitle: _isStudentCertificate
                  ? 'Choose a class and student to fill the certificate from school records.'
                  : 'Enter the details and review the certificate preview.',
              showBackButton: true,
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isStudentCertificate
                            ? 'Student selection'
                            : 'Certificate details',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (_isStudentCertificate) ...[
                        _studentSelector(),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth < 600 ? 1 : 2;
                          final width = columns == 1
                              ? constraints.maxWidth
                              : (constraints.maxWidth - AppSpacing.md) / 2;
                          return Wrap(
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.md,
                            children: _fields.map((field) {
                              return SizedBox(
                                width: width,
                                child: TextFormField(
                                  controller: _controllers[field.key],
                                  maxLines: field.key == 'reasonLeaving'
                                      ? 2
                                      : 1,
                                  decoration: InputDecoration(
                                    labelText: field.label,
                                    border: const OutlineInputBorder(),
                                  ),
                                  onChanged: (_) => setState(() {}),
                                  validator: field.key == 'name'
                                      ? (value) =>
                                            value == null ||
                                                value.trim().isEmpty
                                            ? 'Enter ${field.label.toLowerCase()}'
                                            : null
                                      : null,
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.sm,
                        children: [
                          PrimaryButton(
                            label: 'Print Certificate',
                            icon: Icons.print_outlined,
                            isLoading: _isGenerating,
                            onPressed: _isGenerating
                                ? null
                                : () => _handlePdfAction(download: false),
                          ),
                          OutlinedButton.icon(
                            onPressed: _isGenerating
                                ? null
                                : () => _handlePdfAction(download: true),
                            icon: const Icon(Icons.download_outlined),
                            label: const Text('Download Certificate'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 52),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Certificate preview',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            _CertificatePreview(
              type: widget.type,
              values: _values,
              schoolName: settings.documentSchoolName,
              schoolAddress: settings.schoolAddress,
              logoBytes: settings.schoolLogoBytes,
            ),
          ],
        ),
      ),
    );
  }
}

class _CertificatePreview extends StatelessWidget {
  final CertificateType type;
  final Map<String, String> values;
  final String schoolName;
  final String schoolAddress;
  final Uint8List? logoBytes;

  const _CertificatePreview({
    required this.type,
    required this.values,
    required this.schoolName,
    required this.schoolAddress,
    required this.logoBytes,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: AspectRatio(
          aspectRatio: 1.414,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 940,
              height: 665,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE1E5EE)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 12, 32, 26),
                  child: Column(
                    children: [
                      if (logoBytes != null)
                        SizedBox(
                          height: 80,
                          child: Image.memory(
                            logoBytes!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox.shrink(),
                          ),
                        )
                      else
                        SizedBox(
                          height: 80,
                          child: Image.asset(
                            'assets/images/logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      Text(
                        schoolName.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF163AA8),
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                          fontFamily: 'serif',
                        ),
                      ),
                      const Text(
                        'SCHOOL & COLLEGE',
                        style: TextStyle(
                          color: Color(0xFF163AA8),
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                          fontFamily: 'serif',
                        ),
                      ),
                      if (schoolAddress.isNotEmpty)
                        Text(
                          schoolAddress,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF303040),
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            fontFamily: 'serif',
                          ),
                        ),
                      Container(
                        height: 2,
                        color: Colors.orange,
                        margin: const EdgeInsets.only(top: 8, bottom: 8),
                      ),
                      Container(
                        width: double.infinity,
                        color: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          switch (type) {
                            CertificateType.birth =>
                              'B I R T H   C E R T I F I C A T E',
                            CertificateType.character =>
                              'C H A R A C T E R   C E R T I F I C A T E',
                            CertificateType.experience =>
                              'E X P E R I E N C E   C E R T I F I C A T E',
                          },
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            fontFamily: 'serif',
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: switch (type) {
                          CertificateType.birth => _buildBirthPreview(),
                          CertificateType.character => _buildCharacterPreview(),
                          CertificateType.experience =>
                            _buildExperiencePreview(),
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBirthPreview() {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'To whom it may concern',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                  color: Color(0xFF202033),
                  fontFamily: 'serif',
                ),
              ),
            ),
            Text(
              'Date: ${values['dateOfIssue'] ?? ''}',
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF202033),
                fontFamily: 'serif',
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text.rich(
          TextSpan(
            style: const TextStyle(
              fontSize: 17,
              color: Color(0xFF202033),
              fontFamily: 'serif',
            ),
            children: [
              const TextSpan(text: 'It is certified that '),
              TextSpan(
                text: '$_studentTitle ${values['studentName'] ?? ''}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
              TextSpan(
                text: ' $_parentRelation ${values['fatherName'] ?? ''}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
              TextSpan(
                text:
                    ' is a regular student of our institution and that $_pronoun Date of Birth according to our School record is in figures ',
              ),
              TextSpan(
                text: values['dobFigures'] ?? '',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
              const TextSpan(text: ' in words '),
              TextSpan(
                text: values['dobWords'] ?? '',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
              const TextSpan(text: '.'),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'It is further certified that $_pronoun bears good moral character.',
          style: const TextStyle(
            fontSize: 17,
            color: Color(0xFF202033),
            fontFamily: 'serif',
          ),
        ),
        const Spacer(),
        Align(alignment: Alignment.centerRight, child: _signature('Principal')),
      ],
    );
  }

  String get _studentTitle => switch (values['gender']?.toLowerCase()) {
    'male' => 'Mr.',
    'female' => 'Miss',
    _ => 'Mr./Miss',
  };

  String get _parentRelation =>
      values['gender']?.toLowerCase() == 'female' ? 'D/o' : 'S/o';

  String get _pronoun =>
      values['gender']?.toLowerCase() == 'female' ? 'her' : 'his / her';

  Widget _buildCharacterPreview() {
    return Column(
      children: [
        const SizedBox(height: 24),
        Text(
          'This is to certify that $_studentTitle ${values['studentName'] ?? ''} $_parentRelation ${values['fatherName'] ?? ''}, was a student of this school and bears good moral character. We wish $_pronoun every success and a bright future.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            color: Color(0xFF202033),
            fontFamily: 'serif',
          ),
        ),
        const Spacer(),
        Align(alignment: Alignment.centerRight, child: _signature('Principal')),
      ],
    );
  }

  Widget _buildExperiencePreview() {
    return Column(
      children: [
        const Text(
          '(Issued from School Service Record)',
          style: TextStyle(
            fontSize: 11,
            fontStyle: FontStyle.italic,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'T O   W H O M   I T   M A Y   C O N C E R N',
          style: TextStyle(
            color: Color(0xFF163AA8),
            fontSize: 17,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            fontFamily: 'serif',
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'This is to certify that the following person has served at $schoolName, with the particulars given below:',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF202033),
            fontFamily: 'serif',
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children:
                      [
                            ('Certificate No:', values['certificateNo']),
                            ('Name:', values['name']),
                            ('CNIC No:', values['cnic']),
                            ('Date of Joining:', values['joiningDate']),
                            ('Total Experience:', values['totalExperience']),
                          ]
                          .map(
                            (field) => Expanded(
                              child: _previewField(field.$1, field.$2),
                            ),
                          )
                          .toList(),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  children:
                      [
                            ('Date of Issue:', values['dateOfIssue']),
                            ('S/o, D/o, W/o:', values['parentName']),
                            ('Designation / Subject:', values['designation']),
                            ('Last Working Date:', values['lastWorkingDate']),
                            ('Reason of Leaving:', values['reasonLeaving']),
                          ]
                          .map(
                            (field) => Expanded(
                              child: _previewField(field.$1, field.$2),
                            ),
                          )
                          .toList(),
                ),
              ),
            ],
          ),
        ),
        const Text(
          'During this period, his / her conduct and performance were found satisfactory. We wish him / her every success in all future endeavors.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF202033),
            fontFamily: 'serif',
          ),
        ),
        const SizedBox(height: 22),
        _signatureRow('Administrator'),
      ],
    );
  }

  Widget _previewField(String label, String? value) {
    return Row(
      children: [
        SizedBox(
          width: 178,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF163AA8),
              fontSize: 13,
              fontWeight: FontWeight.bold,
              fontFamily: 'serif',
            ),
          ),
        ),
        Expanded(
          child: Container(
            alignment: Alignment.centerLeft,
            height: 24,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFF606070))),
            ),
            child: Text(
              value?.isNotEmpty == true ? value! : '',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF303040),
                fontSize: 13,
                fontFamily: 'serif',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _signatureRow(String leftLabel) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _signature(leftLabel),
        const Text(
          '(Official Stamp)',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 11,
            fontStyle: FontStyle.italic,
          ),
        ),
        _signature('Principal'),
      ],
    );
  }

  Widget _signature(String label) {
    return SizedBox(
      width: 240,
      child: Column(
        children: [
          const Divider(color: Color(0xFF303040), height: 1),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF163AA8),
              fontSize: 13,
              fontWeight: FontWeight.bold,
              fontFamily: 'serif',
            ),
          ),
        ],
      ),
    );
  }
}
