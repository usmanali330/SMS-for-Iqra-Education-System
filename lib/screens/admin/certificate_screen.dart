import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';

import '../../providers/providers.dart';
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
  bool _isGenerating = false;

  bool get _isBirth => widget.type == CertificateType.birth;

  List<({String key, String label})> get _fields => _isBirth
      ? const [
          (key: 'studentName', label: 'Name of Student'),
          (key: 'fatherName', label: "Father's Name"),
          (key: 'dobFigures', label: 'Date of Birth (figures)'),
          (key: 'dobWords', label: 'Date of Birth (in words)'),
        ]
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
      if (mounted) context.read<SchoolSettingsProvider>().loadSettings();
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
    for (final entry in _controllers.entries)
      entry.key: entry.value.text.trim(),
  };

  Future<void> _handlePdfAction({required bool download}) async {
    if (!_formKey.currentState!.validate()) return;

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
      final fileName = _isBirth
          ? 'Birth_Certificate.pdf'
          : 'Experience_Certificate.pdf';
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
      appBar: CustomAppBar(
        title: _isBirth ? 'Birth Certificate' : 'Experience Certificate',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: _isBirth ? 'Birth Certificate' : 'Experience Certificate',
              subtitle: 'Enter the details and review the certificate preview.',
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
                        'Certificate details',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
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
                                  validator:
                                      field.key ==
                                          (_isBirth ? 'studentName' : 'name')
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

  bool get _isBirth => type == CertificateType.birth;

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
                          _isBirth
                              ? 'B I R T H   C E R T I F I C A T E'
                              : 'E X P E R I E N C E   C E R T I F I C A T E',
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
                        child: _isBirth
                            ? _buildBirthPreview()
                            : _buildExperiencePreview(),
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
        const Text(
          'This is to certify that, according to the admission register and records of this institution,\nthe particulars of the student are as follows:',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: Color(0xFF202033),
            fontFamily: 'serif',
          ),
        ),
        const SizedBox(height: 28),
        _previewFieldRow([
          ('Name of Student:', values['studentName']),
          ("Father's Name:", values['fatherName']),
        ]),
        const SizedBox(height: 18),
        _previewFieldRow([
          ('Date of Birth (figures):', values['dobFigures']),
          ('Date of Birth (in words):', values['dobWords']),
        ]),
        const Spacer(),
        const Text(
          'The above information is correct as per school record. This certificate is issued on the request of the parent / guardian for official purposes only.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF202033),
            fontFamily: 'serif',
          ),
        ),
        const Spacer(),
        _signatureRow('Class Teacher / Clerk'),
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

  Widget _previewFieldRow(List<(String, String?)> fields) {
    return Row(
      children: fields
          .map(
            (field) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _previewField(field.$1, field.$2),
              ),
            ),
          )
          .toList(),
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
