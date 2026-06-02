import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class RecordPaymentScreen extends StatefulWidget {
  const RecordPaymentScreen({super.key});

  @override
  State<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends State<RecordPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _studentIdController = TextEditingController();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();
  final _remarksController = TextEditingController();

  @override
  void dispose() {
    _studentIdController.dispose();
    _amountController.dispose();
    _referenceController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  String? _selectedPaymentMethod = 'Cash';
  final List<String> _paymentMethods = [
    'Cash',
    'Bank Transfer',
    'Cheque',
    'Online',
  ];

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
              title: 'Fee Collection',
              subtitle: 'Record new student fee payment',
            ),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: [
                        _buildResponsiveRow([
                          CustomTextField(
                            controller: _studentIdController,
                            label: 'Student ID / Admission No',
                            hint: 'e.g. STD001',
                            prefixIcon: Icons.search,
                            required: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter student ID';
                              }
                              return null;
                            },
                          ),
                          CustomTextField(
                            controller: _amountController,
                            label: 'Amount Received',
                            hint: '0.00',
                            keyboardType: TextInputType.number,
                            prefixIcon: Icons.currency_rupee,
                            required: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter amount';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Please enter a valid number';
                              }
                              return null;
                            },
                          ),
                        ]),
                        const SizedBox(height: AppSpacing.lg),
                        _buildResponsiveRow([
                          CustomDropdown<String>(
                            label: 'Payment Method',
                            value: _selectedPaymentMethod,
                            items: _paymentMethods,
                            itemLabelBuilder: (val) => val,
                            onChanged: (val) =>
                                setState(() => _selectedPaymentMethod = val),
                          ),
                          CustomTextField(
                            controller: _referenceController,
                            label: 'Transaction ID / Reference',
                            hint: 'Enter reference number',
                          ),
                        ]),
                        const SizedBox(height: AppSpacing.lg),
                        CustomTextField(
                          controller: _remarksController,
                          label: 'Remarks',
                          hint: 'Additional notes',
                          maxLines: 3,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        _buildFormActions(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResponsiveRow(List<Widget> children) {
    if (ResponsiveSize.isMobile(context)) {
      return Column(
        children: children
            .map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: c,
              ),
            )
            .toList(),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children
          .map(
            (c) => Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: c,
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildFormActions() {
    if (ResponsiveSize.isMobile(context)) {
      return Column(
        children: [
          PrimaryButton(
            label: 'Record Payment',
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Payment recorded successfully'),
                  ),
                );
              }
            },
            width: double.infinity,
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: AppSpacing.md),
        PrimaryButton(
          label: 'Record Payment',
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Payment recorded successfully')),
              );
            }
          },
          width: 200,
        ),
      ],
    );
  }
}
