import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class AddNoticeScreen extends StatefulWidget {
  const AddNoticeScreen({super.key});

  @override
  State<AddNoticeScreen> createState() => _AddNoticeScreenState();
}

class _AddNoticeScreenState extends State<AddNoticeScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String? _target;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          const ModuleHeader(
            title: 'Add Notice',
            subtitle: 'Broadcast announcements to school community',
          ),
          const SizedBox(height: AppSpacing.xl),
          CustomTextField(
            label: 'Notice Title',
            controller: _titleController,
            required: true,
          ),
          const SizedBox(height: AppSpacing.md),
          CustomDropdown<String>(
            label: 'Target Audience',
            value: _target,
            items: AppConstants.notificationTargets,
            itemLabelBuilder: (v) => v,
            onChanged: (v) => setState(() => _target = v),
            required: true,
          ),
          const SizedBox(height: AppSpacing.md),
          CustomTextField(
            label: 'Content',
            controller: _contentController,
            maxLines: 5,
            required: true,
          ),
          const SizedBox(height: AppSpacing.xxl),
          PrimaryButton(
            label: 'Publish Notice',
            onPressed: () {
              Navigator.pop(context);
            },
            width: ResponsiveSize.isMobile(context) ? double.infinity : 200,
          ),
        ],
      ),
    );
  }
}
