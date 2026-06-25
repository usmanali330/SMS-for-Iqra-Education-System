import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../themes/app_theme.dart';
import '../utils/utils.dart';

/// A reusable widget that displays school information (logo, name, address)
/// This widget automatically pulls data from SchoolSettingsProvider
class SchoolInfoHeader extends StatelessWidget {
  final double? logoSize;
  final bool showAddress;
  final bool showPhone;
  final bool showEmail;
  final bool showWebsite;
  final TextAlign alignment;

  const SchoolInfoHeader({
    super.key,
    this.logoSize = 60,
    this.showAddress = true,
    this.showPhone = true,
    this.showEmail = true,
    this.showWebsite = false,
    this.alignment = TextAlign.center,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SchoolSettingsProvider>().settings;

    if (settings == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryBlue.withValues(alpha: 0.05),
            AppTheme.primaryBlue.withValues(alpha: 0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: AppTheme.primaryBlue.withValues(alpha: 0.2),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: alignment == TextAlign.center
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          // Logo and School Name
          Row(
            mainAxisAlignment: alignment == TextAlign.center
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              // School Logo
              if (settings.logoBytes != null && settings.logoBytes!.isNotEmpty)
                Container(
                  width: logoSize,
                  height: logoSize,
                  margin: const EdgeInsets.only(right: AppSpacing.md),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.primaryBlue,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.memory(
                      settings.logoBytes!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                          child: Icon(
                            Icons.school,
                            size: (logoSize ?? 60) * 0.6,
                            color: AppTheme.primaryBlue,
                          ),
                        );
                      },
                    ),
                  ),
                )
              else
                Container(
                  width: logoSize,
                  height: logoSize,
                  margin: const EdgeInsets.only(right: AppSpacing.md),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    border: Border.all(
                      color: AppTheme.primaryBlue,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.school,
                    size: (logoSize ?? 60) * 0.6,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              // School Name
              Expanded(
                child: Text(
                  settings.schoolName.isNotEmpty
                      ? settings.schoolName
                      : 'School Name',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryBlue,
                      ),
                  textAlign: alignment,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Address
          if (settings.schoolAddress.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Row(
                mainAxisAlignment: alignment == TextAlign.center
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: AppTheme.secondaryGray,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      settings.schoolAddress,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                      textAlign: alignment,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          // Phone
          if (settings.schoolPhone.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Row(
                mainAxisAlignment: alignment == TextAlign.center
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  Icon(
                    Icons.phone,
                    size: 16,
                    color: AppTheme.secondaryGray,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    settings.schoolPhone,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          // Email
          if (settings.schoolEmail.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Row(
                mainAxisAlignment: alignment == TextAlign.center
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  Icon(
                    Icons.email,
                    size: 16,
                    color: AppTheme.secondaryGray,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    settings.schoolEmail,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          // Website
          if (settings.schoolWebsite.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Row(
                mainAxisAlignment: alignment == TextAlign.center
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  Icon(
                    Icons.language,
                    size: 16,
                    color: AppTheme.secondaryGray,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    settings.schoolWebsite,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.primaryBlue,
                          decoration: TextDecoration.underline,
                        ),
                  ),
                ],
              ),
            ),
          // School Stamp (if available)
          if (settings.stampBytes != null && settings.stampBytes!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.memory(
                        settings.stampBytes!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
