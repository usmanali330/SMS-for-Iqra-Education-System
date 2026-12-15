# Universal school configuration progress

The app now stores optional school-specific configuration alongside the existing settings row. Each installation still uses its own local SQLite database, matching the brief's separate-install model; existing school records are preserved by the version 16 migration.

## Implemented in this pass

- [x] Add backward-compatible JSON configuration storage in database version 16.
- [x] Expand Project Settings with identity, branding colors, address, academic calendar, administration, finance, localization, notification preference, and document fields.
- [x] Validate and preview school logo/stamp uploads, allow replacing/removing them, and store image bytes under the app documents directory.
- [x] Add a resumable first-run setup wizard with optional fields and a required school name.
- [x] Route newly authenticated administrators to setup when settings are missing or setup was left incomplete.
- [x] Apply saved brand colors to the app's Material theme, use the configured document school name at identified PDF/report call sites, and read configured currency in migrated financial displays.
- [x] Keep a central settings service/provider as the source for settings consumers and refresh it after edits.

## Remaining configuration work

- [ ] Add upload and persistence controls for favicon, principal signature, and school header image.
- [ ] Replace free-text date, time, currency, locale, and boolean fields with typed selectors and validation.
- [ ] Apply chosen language, timezone, date/number formats, and RTL direction throughout the app.
- [ ] Wire academic settings such as working days, classes, sections, and session dates into the related workflows.
- [ ] Apply school name, address, contact details, logo, stamp, signatures, headers, and footers consistently to every document, certificate, ID card, receipt, report, and export.
- [ ] Review dashboard, sidebar, top navigation, login, profile, and all module screens for consistent live school identity and logo updates.
- [ ] Connect notification preference settings to supported delivery channels. The current fields collect preferences only; no API credentials are stored or integrated.
- [ ] Finish the page-by-page UI redesign, route authorization review, and responsive checks listed below.

## Verification

- Focused `dart analyze` completed with no errors. It reported 11 informational lint/deprecation notices in touched files.
- `flutter test` passed all 6 tests, including the version 16 settings migration and settings-service serialization/currency test.
- PDF tests print the existing Helvetica Unicode support notices.

# School Management System UI/UX Redesign

## Project inventory

- Frontend: Flutter and Dart, with Provider state management and GoRouter routing.
- Data layer: SQLite through `sqflite`, with repositories and providers for school records. Desktop builds initialize SQLite FFI.
- Supporting services: PDF generation/printing, local file and image handling, and school settings.
- School configuration: each installation has its own SQLite database and school identity/settings record.
- Authentication: the login screen checks for the initial administrator setup and accepts administrator accounts. The signed-in shell redirects to login when there is no current user.
- Scope found: 68 Dart screen files and 72 route declarations, including nested create/edit and examination/accounting workflows.
- Shared UI foundation: `AppTokens`, `AppTheme`, responsive helpers, reusable widgets, and `HomeScreen` shell.

## Module inventory

- [x] Welcome and administrator login/setup
- [x] Application shell, navigation, notifications, profile menu, and theme toggle
- [x] Dashboard foundation and live attendance summary
- [ ] Administrator tools and certificates (full interaction audit)
- [ ] Student management and forms (full interaction audit)
- [ ] Teacher management and forms (full interaction audit)
- [ ] Class management and forms (full interaction audit)
- [ ] Fees and fee forms (full interaction audit)
- [ ] Accounting, payments, receipts, dues, salaries, and warning letters (full interaction audit)
- [ ] Attendance (full interaction audit)
- [ ] Examination dashboard, exams, marks, results, grading, schedules, slips, awards, promotions, and subject workflows
- [ ] Notifications and reminders
- [ ] Transport
- [ ] Hostel
- [ ] Library
- [ ] Timetable and seasonal timetable
- [x] Project settings foundation and first-run configuration

The module list is based on the registered routes and `lib/screens` inventory. The page-by-page interaction audit is still in progress.

## Redesign checklist

- [x] Map top-level architecture, route tree, navigation menu, providers, repositories, and existing test files.
- [x] Establish shared palette updates and reduce gradient use in the signed-in shell.
- [x] Show the active module name in shared top navigation, including mobile widths.
- [x] Display the replacement brand mark in the shared sidebar when no custom school logo is set.
- [x] Persist the light/dark choice using a local preference.
- [x] Improve dark-theme contrast for dialogs and form labels.
- [ ] Inspect and redesign every screen, form, table, and dialog while preserving each module's existing actions and data logic.
- [x] Replace dashboard sample attendance bars with database summaries for the last five days, handling both stored date formats and showing an empty state.
- [ ] Finish dashboard summary and export review.
- [ ] Review role access and authentication across all registered routes.
- [ ] Review responsive behavior on desktop, tablet, and mobile for every module.
- [x] Run the current full test suite and focused static analysis.
- [ ] Complete final static checks and module tests after all page redesign work.

## First redesign foundation pass

The shared tokens use the requested palette. The desktop and mobile shell has a flat workspace background, a solid active navigation state, and a dynamic module title. The replacement logo asset appears in the shared sidebar when no custom school logo is set. Dark theme form and dialog text is clearer, and theme choice is saved locally. Dashboard attendance charts use stored attendance records. Individual module screens remain to be reviewed and redesigned.

## Worktree note

The workspace contains changes that predate this pass, including native platform files, installer artifacts, multiple screens, and the provided logo asset. Those existing changes were preserved.
