import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../utils/utils.dart';
import '../widgets/pagination_footer.dart';
import '../widgets/widgets.dart';
import '../providers/providers.dart';
import '../themes/app_theme.dart';
import '../themes/app_tokens.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _searchController = TextEditingController();
  String _searchQuery = '';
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
        context.read<NotificationProvider>().fetchAllNotifications(
          refresh: true,
        );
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
    _searchController.dispose();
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
      final ok = await context.read<NotificationProvider>().addNotification(
        notification,
      );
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not send notification. Please try again.')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteNotification(
    BuildContext context,
    String notificationId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Notification'),
        content: const Text(
          'Are you sure you want to delete this notification?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      final provider = context.read<NotificationProvider>();
      final deleted = await provider.deleteNotification(notificationId);
      if (!deleted) {
        throw StateError(provider.error ?? 'Notification could not be deleted');
      }

      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Notification deleted')));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not delete notification. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    final isAdmin = user?.role == 'Admin';

    return Scaffold(
      appBar: const CustomAppBar(title: 'Notifications'),
      body: SingleChildScrollView(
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
                      Text(
                        'Create New Notification',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AdaptiveFormGrid(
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
                          CustomDropdown<String>(
                            label: 'Target',
                            value: _selectedTarget,
                            items: const [
                              'All',
                              'Admin',
                              'Teacher',
                              'Student',
                              'Parent',
                            ],
                            itemLabelBuilder: (item) =>
                                item == 'All' ? 'All Roles' : item,
                            onChanged: (v) =>
                                setState(() => _selectedTarget = v ?? 'All'),
                            required: true,
                          ),
                          CustomDropdown<String>(
                            label: 'Category',
                            value: _selectedCategory,
                            items: [
                              'General',
                              'Examination',
                              'Attendance',
                              'Fees',
                              'Events',
                              'Academic',
                              'Emergency',
                            ],
                            itemLabelBuilder: (item) => item,
                            onChanged: (v) => setState(
                              () => _selectedCategory = v ?? 'General',
                            ),
                            required: true,
                          ),
                          CustomDropdown<String>(
                            label: 'Priority',
                            value: _selectedPriority,
                            items: ['Low', 'Medium', 'High', 'Urgent'],
                            itemLabelBuilder: (item) => item,
                            onChanged: (v) =>
                                setState(() => _selectedPriority = v ?? 'Low'),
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
                        validator: (v) => v == null || v.isEmpty
                            ? 'Description is required'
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
          Consumer<ReminderProvider>(
            builder: (context, reminderProvider, _) {
              final role = user?.role.toLowerCase() ?? '';
              final reminders = reminderProvider.pendingReminders
                  .where((reminder) {
                    final target = reminder.reminderType.toLowerCase();
                    return target == 'all' || target.contains(role);
                  })
                  .take(3)
                  .toList();
              if (reminders.isEmpty) return const SizedBox.shrink();
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Active Reminders',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ...reminders.map(
                        (reminder) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.alarm_rounded),
                          title: Text(reminder.title),
                          subtitle: Text(
                            '${reminder.reminderDate} ${reminder.reminderTime}',
                          ),
                          trailing: IconButton(
                            tooltip: 'Mark complete',
                            icon: const Icon(
                              Icons.check_circle_outline_rounded,
                            ),
                            onPressed: () =>
                                reminderProvider.markAsCompleted(reminder.id),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _searchController,
            onChanged: (value) =>
                setState(() => _searchQuery = value.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Search notifications',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Consumer<NotificationProvider>(
            builder: (context, provider, _) => provider.unreadCount == 0
                ? const SizedBox.shrink()
                : Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: user == null
                          ? null
                          : () => provider.markAllAsRead(user.id),
                      icon: const Icon(Icons.done_all_rounded),
                      label: Text('Mark all read (${provider.unreadCount})'),
                    ),
                  ),
          ),
          Consumer<NotificationProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const LoadingWidget();
              }

              final visibleNotifications = isAdmin
                  ? provider.notifications
                  : provider.notifications.where((n) {
                      final target = n.targetUsers.toLowerCase();
                      final userRole = user?.role.toLowerCase() ?? '';

                      // Case-insensitive check and handle pluralization
                      // e.g. "Teacher" role should see "Teacher", "Teachers", "all"
                      if (target == 'all') return true;
                      if (target.contains(userRole)) return true;

                      // Check for plural version
                      if (userRole.isNotEmpty &&
                          target.contains('${userRole}s')) {
                        return true;
                      }

                      // If userRole is "Parent", check if target contains "Parents"
                      return false;
                    }).toList();
              final searchedNotifications = visibleNotifications.where((
                notification,
              ) {
                if (_searchQuery.isEmpty) return true;
                return notification.title.toLowerCase().contains(
                      _searchQuery,
                    ) ||
                    notification.description.toLowerCase().contains(
                      _searchQuery,
                    ) ||
                    notification.category.toLowerCase().contains(_searchQuery);
              }).toList();

              if (searchedNotifications.isEmpty) {
                return const EmptyState(
                  icon: Icons.notifications_none,
                  title: 'No Notifications',
                  message: 'Notifications will appear here',
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: searchedNotifications.length,
                itemBuilder: (context, index) {
                  final notification = searchedNotifications[index];
                  final theme = Theme.of(context);
                  final isUnread = !provider.isRead(notification.id);

                  return Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    color: isUnread
                        ? theme.colorScheme.primaryContainer.withValues(
                            alpha: 0.1,
                          )
                        : null,
                    child: InkWell(
                      onTap: () async {
                        // Mark as read when tapped
                        final user = context.read<UserProvider>().currentUser;
                        if (user != null) {
                          await provider.markAsRead(notification.id, user.id);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(AppTokens.space8),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(AppTokens.radius10),
                                  ),
                                  child: Icon(
                                    Icons.notifications_active_outlined,
                                    color: theme.colorScheme.primary,
                                    size: 20,
                                  ),
                                ),
                                if (isUnread)
                                  Positioned(
                                    right: AppTokens.space4,
                                    top: AppTokens.space4,
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: AppTheme.danger,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                              ],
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
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: isUnread
                                                    ? FontWeight.bold
                                                    : FontWeight.w700,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (isAdmin) ...[
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 20,
                                          ),
                                          onPressed: () => _deleteNotification(
                                            context,
                                            notification.id,
                                          ),
                                          tooltip: 'Delete',
                                          color: theme.colorScheme.error,
                                        ),
                                      ],
                                      const SizedBox(width: AppSpacing.sm),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppTokens.space8,
                                          vertical: AppTokens.space4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme
                                              .colorScheme
                                              .surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          notification.targetUsers,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppTokens.space8),
                                  Text(
                                    notification.description,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: AppTokens.space12),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today,
                                        size: 12,
                                        color: theme
                                            .colorScheme
                                            .onSurfaceVariant
                                            .withValues(alpha: 0.7),
                                      ),
                                      const SizedBox(width: AppTokens.space4),
                                      Text(
                                        DateFormat(
                                          'MMM dd, yyyy HH:mm',
                                        ).format(notification.createdDate),
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant
                                                  .withValues(alpha: 0.7),
                                            ),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Icon(
                                        Icons.category,
                                        size: 12,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: AppTokens.space4),
                                      Text(
                                        notification.category,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: theme.colorScheme.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      if (notification.priority == 'High' ||
                                          notification.priority ==
                                              'Urgent') ...[
                                        const SizedBox(width: AppSpacing.md),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppTokens.space4,
                                            vertical: AppTokens.space4,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                notification.priority ==
                                                    'Urgent'
                                                ? AppTokens.error.withValues(
                                                    alpha: 0.1,
                                                  )
                                                : AppTokens.orange.withValues(
                                                    alpha: 0.1,
                                                  ),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: Text(
                                            notification.priority,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  color:
                                                      notification.priority ==
                                                          'Urgent'
                                                      ? AppTokens.error
                                                      : AppTokens.orange,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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
    ),
  );
}
}
