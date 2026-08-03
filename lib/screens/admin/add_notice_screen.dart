import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/notice_model.dart';
import '../../providers/notice_provider.dart';
import '../../providers/providers.dart' hide NoticeProvider;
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
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (_titleController.text.trim().isEmpty ||
        _contentController.text.trim().isEmpty ||
        _target == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final user = context.read<UserProvider>().currentUser;
    final notice = NoticeModel(
      title: _titleController.text.trim(),
      description: _contentController.text.trim(),
      category: _target,
      createdBy: user?.name ?? 'Admin',
      createdDate: DateTime.now().toIso8601String(),
    );

    final ok = await context.read<NoticeProvider>().addNotice(notice);
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notice published')),
      );
      context.go('/administrator');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<NoticeProvider>().errorMessage ?? 'Failed to publish')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          ModuleHeader(
            title: 'Add Notice',
            subtitle: 'Broadcast announcements to school community',
            showBackButton: true,
            onBackTap: () => context.go('/administrator'),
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
            onPressed: _publish,
            isLoading: _isSaving,
            width: ResponsiveSize.isMobile(context) ? double.infinity : 200,
          ),
        ],
      ),
    );
  }
}
