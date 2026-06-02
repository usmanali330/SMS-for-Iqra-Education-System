import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';
import '../../themes/app_theme.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedTarget = 'All';
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _sendNotification() {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        final notification = AppNotification(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _titleController.text,
          message: _messageController.text,
          target: _selectedTarget,
          createdAt: DateTime.now(),
        );
        context.read<NotificationProvider>().addNotification(notification);
        setState(() => _isLoading = false);
        _titleController.clear();
        _messageController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification sent successfully!')),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);
    final user = context.watch<UserProvider>().currentUser;
    final isAdmin = user?.role == 'Admin';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Notifications',
            subtitle: isAdmin
                ? 'Send and manage school-wide notifications'
                : 'Stay updated with school announcements',
          ),
          const SizedBox(height: AppSpacing.xl),
          if (isAdmin)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isMobile)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 2,
                              child: CustomTextField(
                                label: 'Title',
                                controller: _titleController,
                                hint: 'Enter title',
                                required: true,
                                validator: (v) => v == null || v.isEmpty
                                    ? 'Title is required'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              flex: 2,
                              child: CustomDropdown<String>(
                                label: 'Target',
                                value: _selectedTarget,
                                items: AppConstants.notificationTargets,
                                itemLabelBuilder: (item) => item,
                                onChanged: (v) => setState(
                                  () => _selectedTarget = v ?? 'All',
                                ),
                                required: true,
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            CustomTextField(
                              label: 'Title',
                              controller: _titleController,
                              hint: 'Enter title',
                              required: true,
                              validator: (v) => v == null || v.isEmpty
                                  ? 'Title is required'
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            CustomDropdown<String>(
                              label: 'Target',
                              value: _selectedTarget,
                              items: AppConstants.notificationTargets,
                              itemLabelBuilder: (item) => item,
                              onChanged: (v) => setState(
                                () => _selectedTarget = v ?? 'All',
                              ),
                              required: true,
                            ),
                          ],
                        ),
                      const SizedBox(height: AppSpacing.lg),
                      CustomTextField(
                        label: 'Message',
                        controller: _messageController,
                        hint: 'Enter notification message',
                        maxLines: 3,
                        required: true,
                        validator: (v) => v == null || v.isEmpty
                            ? 'Message is required'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      PrimaryButton(
                        label: 'Send Notification',
                        onPressed: _sendNotification,
                        isLoading: _isLoading,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (isAdmin) const SizedBox(height: AppSpacing.xl),
          Consumer<NotificationProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const LoadingWidget();
              }

              // Teachers see notifications targeted to 'All' or 'Teachers'
              final visibleNotifications = isAdmin
                  ? provider.notifications
                  : provider.notifications.where((n) {
                      return n.target == 'All' || n.target == 'Teachers';
                    }).toList();

              if (visibleNotifications.isEmpty) {
                return const EmptyState(
                  icon: Icons.notifications_none,
                  title: 'No Notifications',
                  message: 'Sent notifications will appear here',
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: visibleNotifications.length,
                itemBuilder: (context, index) {
                  final notification = visibleNotifications[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlue.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.notifications_active_outlined,
                              color: AppTheme.primaryBlue,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notification.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.textDark,
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.secondaryGrayLight,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        notification.target,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: AppTheme.textSecondary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  notification.message,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: AppTheme.textSecondary,
                                        height: 1.5,
                                      ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  notification.createdAt.toString().split(
                                    '.',
                                  )[0],
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: AppTheme.mediumGray),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
