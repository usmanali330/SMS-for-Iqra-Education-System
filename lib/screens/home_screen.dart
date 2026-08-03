import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../themes/app_theme.dart';
import '../utils/utils.dart';
import '../providers/providers.dart';

class HomeScreen extends StatefulWidget {
  final Widget child;
  const HomeScreen({super.key, required this.child});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSidebarOpen = true;
  bool _showProfileMenu = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final LayerLink _profileMenuLink = LayerLink();

  List<({String title, IconData icon, String route})> _getFilteredNavItems(
    String? role,
  ) {
    final List<({String title, IconData icon, String route})> allItems = [
      (title: 'Dashboard', icon: Icons.home_rounded, route: '/'),
      (
        title: 'Administrator',
        icon: Icons.admin_panel_settings_rounded,
        route: '/administrator',
      ),
      (title: 'Students', icon: Icons.school_rounded, route: '/students'),
      (title: 'Teachers', icon: Icons.person_rounded, route: '/teachers'),
      (title: 'Classes', icon: Icons.class_rounded, route: '/classes'),
      (title: 'Fees', icon: Icons.payments_rounded, route: '/fees'),
      (
        title: 'Accounting',
        icon: Icons.account_balance_wallet_rounded,
        route: '/accounting',
      ),
      (
        title: 'Attendance',
        icon: Icons.how_to_reg_rounded,
        route: '/attendance',
      ),
      (
        title: 'Examination',
        icon: Icons.assignment_rounded,
        route: '/examination',
      ),
      (
        title: 'Notifications',
        icon: Icons.notifications_rounded,
        route: '/notification',
      ),
      (title: 'Reminders', icon: Icons.schedule_rounded, route: '/reminder'),
      (
        title: 'Transport',
        icon: Icons.directions_bus_rounded,
        route: '/transport',
      ),
      (title: 'Library', icon: Icons.library_books_rounded, route: '/library'),
      (
        title: 'Timetable',
        icon: Icons.calendar_today_rounded,
        route: '/timetable',
      ),
      (title: 'Settings', icon: Icons.settings_rounded, route: '/settings'),
    ];

    // Teacher Portal - Limited access
    if (role == 'Teacher') {
      return allItems.where((item) {
        return [
          'Dashboard',
          'Attendance',
          'Timetable',
          'Notifications',
          'Reminders',
          'Examination',
        ].contains(item.title);
      }).toList();
    }

    // Student Portal - View only access
    if (role == 'Student') {
      return [
        (
          title: 'Dashboard',
          icon: Icons.home_rounded,
          route: '/student-dashboard',
        ),
        (
          title: 'Timetable',
          icon: Icons.calendar_today_rounded,
          route: '/student-timetable',
        ),
        (title: 'Grades', icon: Icons.grade_rounded, route: '/student-grades'),
        (
          title: 'Attendance',
          icon: Icons.how_to_reg_rounded,
          route: '/student-attendance',
        ),
        (
          title: 'Notifications',
          icon: Icons.notifications_active_rounded,
          route: '/notification',
        ),
        (title: 'Reminders', icon: Icons.schedule_rounded, route: '/reminder'),
        (
          title: 'Notices',
          icon: Icons.notifications_rounded,
          route: '/student-notices',
        ),
        (
          title: 'Profile',
          icon: Icons.person_rounded,
          route: '/student-profile',
        ),
      ];
    }

    // Parent Portal - Child monitoring access
    if (role == 'Parent') {
      return [
        (
          title: 'Dashboard',
          icon: Icons.home_rounded,
          route: '/parent-dashboard',
        ),
        (
          title: 'Attendance',
          icon: Icons.how_to_reg_rounded,
          route: '/parent-attendance',
        ),
        (title: 'Grades', icon: Icons.grade_rounded, route: '/parent-grades'),
        (
          title: 'Fees',
          icon: Icons.account_balance_wallet_rounded,
          route: '/parent-fees',
        ),
        (
          title: 'Report Cards',
          icon: Icons.assignment_rounded,
          route: '/parent-reports',
        ),
        (
          title: 'Notifications',
          icon: Icons.notifications_active_rounded,
          route: '/notification',
        ),
        (title: 'Reminders', icon: Icons.schedule_rounded, route: '/reminder'),
        (
          title: 'Notices',
          icon: Icons.notifications_rounded,
          route: '/parent-notices',
        ),
        (
          title: 'Timetable',
          icon: Icons.calendar_today_rounded,
          route: '/parent-timetable',
        ),
        (
          title: 'Profile',
          icon: Icons.person_rounded,
          route: '/parent-profile',
        ),
      ];
    }

    // Admin Portal - Full access (default)
    return allItems;
  }

  int _getSelectedIndex(
    BuildContext context,
    List<({String title, IconData icon, String route})> items,
  ) {
    final String location = GoRouterState.of(context).uri.path;
    final exactIndex = items.indexWhere((item) => item.route == location);
    if (exactIndex != -1) return exactIndex;
    return items.indexWhere(
      (item) => item.route != '/' && location.startsWith(item.route),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.currentUser;

    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/role-selection');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final navItems = _getFilteredNavItems(user.role);
    final selectedIndex = _getSelectedIndex(context, navItems);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: isMobile
          ? Drawer(
              child: _buildSidebar(context, navItems, selectedIndex, false),
            )
          : null,
      body: SafeArea(
        child: Row(
          children: [
            if (!isMobile)
              _buildSidebar(context, navItems, selectedIndex, !_isSidebarOpen),
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    children: [
                      _buildHeader(context, navItems),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Theme.of(context).scaffoldBackgroundColor,
                                AppTheme.primaryBlueLight.withValues(
                                  alpha: 0.45,
                                ),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: widget.child,
                        ),
                      ),
                    ],
                  ),
                  if (_showProfileMenu) ...[
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: () => setState(() => _showProfileMenu = false),
                        behavior: HitTestBehavior.translucent,
                      ),
                    ),
                    CompositedTransformFollower(
                      link: _profileMenuLink,
                      showWhenUnlinked: false,
                      targetAnchor: Alignment.bottomRight,
                      followerAnchor: Alignment.topRight,
                      offset: const Offset(0, 8),
                      child: _buildProfileDropdown(context),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(
    BuildContext context,
    List<({String title, IconData icon, String route})> navItems,
    int selectedIndex,
    bool isCollapsed,
  ) {
    final isTablet = ResponsiveSize.isTablet(context);
    final sidebarWidth = isCollapsed ? 88.0 : (isTablet ? 240.0 : 280.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: sidebarWidth,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: const Border(
          right: BorderSide(color: AppTheme.border, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlueDark.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(8, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSidebarHeader(isCollapsed),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: navItems.length,
              itemBuilder: (context, index) {
                final isSelected = selectedIndex == index;
                final item = navItems[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        context.go(item.route);
                        if (ResponsiveSize.isMobile(context)) {
                          Navigator.pop(context);
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(
                          horizontal: isCollapsed ? 0 : 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? AppTheme.primaryGradient
                              : null,
                          color: isSelected ? null : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppTheme.primaryBlue.withValues(
                                      alpha: 0.22,
                                    ),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: isCollapsed
                              ? MainAxisAlignment.center
                              : MainAxisAlignment.start,
                          children: [
                            Icon(
                              item.icon,
                              size: 22,
                              color: isSelected
                                  ? AppTheme.white
                                  : AppTheme.textSecondary,
                            ),
                            if (!isCollapsed) ...[
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: isSelected
                                            ? AppTheme.white
                                            : AppTheme.textSecondary,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          _buildSidebarFooter(isCollapsed),
        ],
      ),
    );
  }

  Widget _buildSidebarHeader(bool isCollapsed) {
    final settingsProvider = context.watch<SchoolSettingsProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final schoolSettings = settingsProvider.settings;
    final logoBytes = settingsProvider.schoolLogoBytes;
    final String schoolName = schoolSettings?.schoolName ?? 'EDUCORE';
    final String schoolSubtitle = schoolSettings != null
        ? 'School ERP'
        : 'Management System';

    return Container(
      height: 90,
      padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 0 : 24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.dividerColor, width: 0.5),
        ),
      ),
      child: isCollapsed
          ? _buildLogoMark(logoBytes, size: 42, iconSize: 24)
          : Row(
              children: [
                _buildLogoMark(logoBytes, size: 44, iconSize: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        schoolName.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: isDark
                              ? theme.colorScheme.primary
                              : AppTheme.primaryBlueDark,
                        ),
                      ),
                      Text(
                        schoolSubtitle,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSidebarFooter(bool isCollapsed) {
    if (isCollapsed) return const SizedBox(height: 20);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlueLight.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.help_outline,
                  size: 20,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 12),
                Text(
                  'Help Center',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    List<({String title, IconData icon, String route})> navItems,
  ) {
    final isMobile = ResponsiveSize.isMobile(context);
    final theme = Theme.of(context);
    final themeProvider = context.watch<ThemeProvider>();
    final String location = GoRouterState.of(context).uri.path;
    final foregroundColor = theme.colorScheme.onSurface;
    final mutedColor = foregroundColor.withValues(alpha: 0.64);
    final schoolName = context.watch<SchoolSettingsProvider>().schoolName;

    final bool isSubRoute = !navItems.any((item) => item.route == location);

    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.96),
        border: Border(
          bottom: BorderSide(
            color: theme.dividerColor.withValues(alpha: 0.7),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (isSubRoute)
            IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: foregroundColor,
                size: 20,
              ),
              onPressed: () {
                if (GoRouter.of(context).canPop()) {
                  context.pop();
                } else {
                  final segments = location.split('/');
                  if (segments.length > 2) {
                    context.go('/${segments[1]}');
                  } else {
                    context.go('/');
                  }
                }
              },
              tooltip: 'Back',
            )
          else
            IconButton(
              icon: Icon(
                isMobile
                    ? Icons.menu_rounded
                    : (_isSidebarOpen
                          ? Icons.menu_open_rounded
                          : Icons.menu_rounded),
                color: foregroundColor,
              ),
              onPressed: () {
                if (isMobile) {
                  _scaffoldKey.currentState?.openDrawer();
                } else {
                  setState(() => _isSidebarOpen = !_isSidebarOpen);
                }
              },
            ),
          const SizedBox(width: 16),
          if (!isMobile)
            Text(
              schoolName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          const Spacer(),
          Row(
            children: [
              _buildHeaderIconButton(
                context: context,
                icon: themeProvider.isDarkMode
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                onPressed: () => themeProvider.toggleTheme(),
                tooltip: 'Toggle Theme',
              ),
              const SizedBox(width: 12),
              _buildNotificationButton(context),
              const SizedBox(width: 20),
              Container(
                height: 40,
                width: 1,
                color: theme.dividerColor.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 20),
              _buildProfileSection(
                context,
                isMobile,
                foregroundColor,
                mutedColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationButton(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();
    final unreadCount = notificationProvider.unreadCount;
    final theme = Theme.of(context);

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            icon: Icon(
              Icons.notifications_none_rounded,
              color: theme.colorScheme.onSurface,
              size: 20,
            ),
            onPressed: () => context.go('/notification'),
            tooltip: 'Notifications',
          ),
        ),
        if (unreadCount > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.danger,
                shape: unreadCount < 10 ? BoxShape.circle : BoxShape.rectangle,
                borderRadius: unreadCount >= 10
                    ? BorderRadius.circular(8)
                    : null,
                border: Border.all(
                  color: theme.colorScheme.surface,
                  width: 1.5,
                ),
              ),
              child: Text(
                unreadCount > 99 ? '99+' : unreadCount.toString(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: unreadCount < 10 ? 9 : 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeaderIconButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
    bool hasBadge = false,
  }) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            icon: Icon(icon, color: theme.colorScheme.onSurface, size: 20),
            onPressed: onPressed,
            tooltip: tooltip,
          ),
        ),
        if (hasBadge)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppTheme.danger,
                shape: BoxShape.circle,
                border: Border.all(
                  color: theme.colorScheme.surface,
                  width: 1.5,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProfileDropdown(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 12,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(12),
      color: theme.cardColor,
      child: Container(
        width: 210,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.6)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              dense: true,
              leading: const Icon(Icons.settings_rounded, size: 22),
              title: const Text(
                'Settings',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                setState(() => _showProfileMenu = false);
                context.go('/settings');
              },
            ),
            Divider(
              height: 1,
              color: theme.dividerColor.withValues(alpha: 0.5),
            ),
            ListTile(
              dense: true,
              leading: const Icon(
                Icons.logout_rounded,
                color: AppTheme.danger,
                size: 22,
              ),
              title: const Text(
                'Logout',
                style: TextStyle(
                  color: AppTheme.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () {
                setState(() => _showProfileMenu = false);
                context.read<UserProvider>().logout(context);
                context.go('/role-selection');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection(
    BuildContext context,
    bool isMobile,
    Color foregroundColor,
    Color mutedColor,
  ) {
    final user = context.watch<UserProvider>().currentUser;
    final isTablet = ResponsiveSize.isTablet(context);

    return CompositedTransformTarget(
      link: _profileMenuLink,
      child: InkWell(
        onTap: () => setState(() => _showProfileMenu = !_showProfileMenu),
        borderRadius: BorderRadius.circular(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isMobile && !isTablet)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    user?.name ?? 'Guest',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: foregroundColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    user?.role ?? 'Unauthorized',
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.accentTeal.withValues(alpha: 0.35),
                  width: 2,
                ),
              ),
              child: const CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.primaryBlueLight,
                child: Icon(Icons.person_rounded, color: AppTheme.primaryBlue),
              ),
            ),
            if (!isMobile) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: mutedColor,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLogoMark(
    Uint8List? logoBytes, {
    required double size,
    required double iconSize,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: logoBytes == null ? AppTheme.primaryGradient : null,
        color: logoBytes == null ? null : AppTheme.white,
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: logoBytes == null
          ? Icon(Icons.school, color: Colors.white, size: iconSize)
          : Image.memory(logoBytes, fit: BoxFit.cover),
    );
  }
}
