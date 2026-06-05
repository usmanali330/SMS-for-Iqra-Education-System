import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../utils/pdf_helper.dart';

class WarningLetterScreen extends StatefulWidget {
  const WarningLetterScreen({super.key});

  @override
  State<WarningLetterScreen> createState() => _WarningLetterScreenState();
}

class _WarningLetterScreenState extends State<WarningLetterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _recipientController = TextEditingController();
  final _subjectController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  void dispose() {
    _recipientController.dispose();
    _subjectController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _handleGenerate() async {
    if (_formKey.currentState!.validate()) {
      final pdfData = await PdfHelper.generateWarningLetter(
        recipientName: _recipientController.text,
        subject: _subjectController.text,
        content: _contentController.text,
        date: DateTimeHelper.formatDate(DateTime.now()),
      );
      await PdfHelper.printReceipt(pdfData);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Issue Warning',
              subtitle: 'Generate a warning letter for staff or students',
            ),
            const SizedBox(height: AppSpacing.xl),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    AdaptiveFormGrid(
                      children: [
                        CustomTextField(
                          controller: _recipientController,
                          label: 'Recipient Name/ID',
                          hint: 'Enter name or ID',
                          required: true,
                        ),
                        CustomTextField(
                          controller: _subjectController,
                          label: 'Subject',
                          hint: 'e.g. Repeated Absence',
                          required: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      controller: _contentController,
                      label: 'Letter Content',
                      hint: 'Describe the reason for warning...',
                      maxLines: 8,
                      required: true,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    PrimaryButton(
                      label: 'Generate & Print',
                      onPressed: _handleGenerate,
                      width: double.infinity,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
