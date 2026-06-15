# TODO

- [x] Step 1: Fix missing extension-method scope for SchoolSettings/SettingsModel mappings.
  - Update imports / call sites in:
    - lib/providers/providers.dart
    - lib/services/app_bootstrap_service.dart
    - lib/screens/project_settings_screen.dart

- [x] Step 2: Fix SchoolSettings ↔ SettingsModel type mismatch in ProjectSettingsScreen.

- [x] Step 3: Fix NotificationRepository method/type mismatch.
  - Ensure notification_provider.dart imports the correct repository and uses the correct method names.

- [x] Step 4: Re-run `flutter analyze` to confirm compilation succeeds.


