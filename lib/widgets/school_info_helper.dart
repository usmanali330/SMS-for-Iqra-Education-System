import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../services/settings_service.dart';

/// Settings Helper Widget
/// 
/// Provides easy access to school settings throughout the app.
/// Use this widget to display school information anywhere.
class SchoolInfoHelper {
  /// Get school name from settings
  static String getSchoolName(BuildContext context) {
    final settings = context.watch<SchoolSettingsProvider>().settings;
    return settings?.schoolName ?? 'Enterprise School';
  }

  /// Get school logo (if available)
  static Widget? getSchoolLogo(BuildContext context, {double? height, double? width}) {
    final settingsProvider = context.watch<SchoolSettingsProvider>();
    final logoBytes = settingsProvider.schoolLogoBytes;
    
    if (logoBytes != null) {
      return Image.memory(
        logoBytes,
        height: height ?? 50,
        width: width ?? 50,
        fit: BoxFit.contain,
      );
    }
    return null;
  }

  /// Get formatted school header for screens
  static Widget buildSchoolHeader(BuildContext context, {bool showLogo = true}) {
    final settings = context.watch<SchoolSettingsProvider>().settings;
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Row(
      children: [
        if (showLogo && settings?.logoPath != null)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: isMobile ? 20 : 25,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Icon(Icons.school, color: Colors.white, size: isMobile ? 20 : 25),
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                settings?.schoolName ?? 'Enterprise School',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (!isMobile && settings?.schoolMotto != null && settings!.schoolMotto.isNotEmpty)
                Text(
                  settings.schoolMotto,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Get academic session display
  static String getAcademicSession(BuildContext context) {
    final settings = context.watch<SchoolSettingsProvider>().settings;
    return settings?.academicSession ?? '2024-2025';
  }

  /// Get principal name
  static String getPrincipalName(BuildContext context) {
    final settings = context.watch<SchoolSettingsProvider>().settings;
    return settings?.principalName ?? 'Principal';
  }

  /// Get school contact info
  static Map<String, String> getContactInfo(BuildContext context) {
    final settings = context.watch<SchoolSettingsProvider>().settings;
    return {
      'phone': settings?.schoolPhone ?? '',
      'email': settings?.schoolEmail ?? '',
      'website': settings?.schoolWebsite ?? '',
      'address': settings?.schoolAddress ?? '',
    };
  }
}

/// School Header Widget - Can be used in any screen
class SchoolHeader extends StatelessWidget {
  final bool showLogo;
  final bool showSession;
  final VoidCallback? onNotificationTap;
  final int? notificationCount;

  const SchoolHeader({
    super.key,
    this.showLogo = true,
    this.showSession = false,
    this.onNotificationTap,
    this.notificationCount,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SchoolSettingsProvider>().settings;
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (showLogo)
            CircleAvatar(
              radius: isMobile ? 25 : 30,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: Icon(Icons.school, color: Colors.white, size: isMobile ? 25 : 30),
            ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  settings?.schoolName ?? 'Enterprise School',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (showSession && settings?.academicSession != null)
                  Text(
                    'Session: ${settings!.academicSession}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                  ),
              ],
            ),
          ),
          if (onNotificationTap != null)
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                  onPressed: onNotificationTap,
                ),
                if (notificationCount != null && notificationCount! > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        notificationCount! > 99 ? '99+' : '$notificationCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Settings-aware widget that rebuilds when settings change
class SettingsConsumer extends StatelessWidget {
  final Widget Function(BuildContext context, dynamic settings) builder;

  const SettingsConsumer({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SchoolSettingsProvider>().settings;
    return builder(context, settings);
  }
}
