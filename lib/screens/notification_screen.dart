import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/utils.dart';
import '../widgets/pagination_footer.dart';
import '../widgets/widgets.dart';
import '../providers/providers.dart';
import '../models/models.dart';
import '../themes/app_theme.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedTarget = 'All';
  String _selectedCategory = 'General';
  String _selectedPriority = 'Low';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<UserProvider>().currentUser;
      final isAdmin = user?.role == 'Admin';
      if (isAdmin) {
        context.read<NotificationProvider>().fetchAllNotifications(refresh: true);
      } else {
        context.read<NotificationProvider>().fetchNotifications(
          int.tryParse(user?.id ?? '1') ?? 1,
          role: user?.role,
          refresh: true,
        );
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _sendNotification() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final user = context.read<UserProvider>().currentUser;
    
    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      targetUsers: _selectedTarget,
      priority: _selectedPriority,
      createdBy: user?.name ?? 'Admin',
      createdDate: DateTime.now(),
    );

    try {
      final ok = await context.read<NotificationProvider>().addNotification(notification);
      if (!mounted) return;
      
      if (ok) {
        _titleController.clear();
        _descriptionController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification sent successfully!')),
        );
      } else {
        final provider = context.read<NotificationProvider>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.error ?? 'Failed to send')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      AdaptiveFormGrid(
                        children: [
                          CustomTextField(
                            label: 'Title',
                            controller: _titleController,
                            hint: 'Enter title',
                            required: true,
                            validator: (v) => v == null || v.isEmpty ? 'Title is required' : null,
                          ),
                          CustomDropdown<String>(
                            label: 'Target',
                            value: _selectedTarget,
                            items: const ['All', 'Admin', 'Teacher', 'Student', 'Parent'],
                            itemLabelBuilder: (item) => item == 'All' ? 'All Roles' : '${item}s',
                            onChanged: (v) => setState(() => _selectedTarget = v ?? 'All'),
                            required: true,
                          ),
                          CustomDropdown<String>(
                            label: 'Category',
                            value: _selectedCategory,
                            items: ['General', 'Examination', 'Attendance', 'Fees', 'Events', 'Academic', 'Emergency'],
                            itemLabelBuilder: (item) => item,
                            onChanged: (v) => setState(() => _selectedCategory = v ?? 'General'),
                            required: true,
                          ),
                          CustomDropdown<String>(
                            label: 'Priority',
                            value: _selectedPriority,
                            items: ['Low', 'Medium', 'High', 'Urgent'],
                            itemLabelBuilder: (item) => item,
                            onChanged: (v) => setState(() => _selectedPriority = v ?? 'Low'),
                            required: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      CustomTextField(
                        label: 'Description',
                        controller: _descriptionController,
                        hint: 'Enter notification description',
                        maxLines: 3,
                        required: true,
                        validator: (v) => v == null || v.isEmpty ? 'Description is required' : null,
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

              final visibleNotifications = isAdmin
                  ? provider.notifications
                  : provider.notifications.where((n) {
                      final target = n.targetUsers.toLowerCase();
                      final userRole = user?.role?.toLowerCase() ?? '';
                      
                      // Case-insensitive check and handle pluralization
                      // e.g. "Teacher" role should see "Teacher", "Teachers", "all"
                      if (target == 'all') return true;
                      if (target.contains(userRole)) return true;
                      
                      // Check for plural version
                      if (userRole.isNotEmpty && target.contains('${userRole}s')) return true;
                      
                      // If userRole is "Parent", check if target contains "Parents"
                      return false;
                    }).toList();

              if (visibleNotifications.isEmpty) {
                return const EmptyState(
                  icon: Icons.notifications_none,
                  title: 'No Notifications',
                  message: 'Notifications will appear here',
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: visibleNotifications.length,
                itemBuilder: (context, index) {
                  final notification = visibleNotifications[index];
                  final theme = Theme.of(context);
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
                              color: theme.colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.notifications_active_outlined,
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notification.title,
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        notification.targetUsers,
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  notification.description,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Text(
                                      notification.createdDate.toIso8601String().split('T').first,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Text(
                                      notification.category,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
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
          Consumer<NotificationProvider>(
            builder: (context, provider, _) => PaginationFooter(
              loadedCount: provider.notifications.length,
              totalCount: provider.totalNotifications,
              hasMore: provider.hasMore,
              isLoadingMore: provider.isLoadingMore,
              onLoadMore: provider.loadMoreNotifications,
              onRefresh: () => isAdmin
                  ? provider.fetchAllNotifications(refresh: true)
                  : provider.fetchNotifications(
                      int.tryParse(user?.id ?? '1') ?? 1,
                      role: user?.role,
                      refresh: true,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
