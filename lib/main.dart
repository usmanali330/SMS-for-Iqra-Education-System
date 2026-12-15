import 'dart:async';
import 'dart:io' show Directory, File, FileMode, Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'database/database_helper.dart';
import 'themes/app_theme.dart';
import 'providers/providers.dart' hide NoticeProvider, TimetableProvider;
import 'providers/student_provider.dart';
import 'providers/teacher_provider.dart';
import 'providers/class_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/accounting_provider.dart';
import 'providers/fee_provider.dart';
import 'providers/exam_provider.dart';
import 'providers/subject_provider.dart';
import 'providers/notice_provider.dart';
import 'providers/timetable_provider.dart';
import 'providers/promotion_provider.dart';
import 'providers/hostel_provider.dart';
import 'services/app_bootstrap_service.dart';

import 'routes/app_router.dart';

final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    _logApplicationError(
      details.exception,
      details.stack ?? StackTrace.current,
    );
    _showApplicationError();
  };

  await runZonedGuarded<Future<void>>(
    () async {
      if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
        // Initialize FFI
        sqfliteFfiInit();
        databaseFactory = databaseFactoryFfi;
      }

      final dbHelper = DatabaseHelper();
      // Force a database initialization
      await dbHelper.database;

      runApp(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ThemeProvider()),
            ChangeNotifierProvider(create: (_) => UserProvider()),
            ChangeNotifierProvider(create: (_) => ExaminationProvider()),
            ChangeNotifierProvider(create: (_) => ReminderProvider()),
            ChangeNotifierProvider(create: (_) => TransportProvider()),
            ChangeNotifierProvider(create: (_) => LibraryProvider()),
            ChangeNotifierProvider(create: (_) => SchoolSettingsProvider()),
            ChangeNotifierProvider(create: (_) => AdminProvider()),
            ChangeNotifierProvider(create: (_) => StudentProvider()),
            ChangeNotifierProvider(create: (_) => TeacherProvider()),
            ChangeNotifierProvider(create: (_) => ClassProvider()),
            ChangeNotifierProvider(create: (_) => AttendanceProvider()),
            ChangeNotifierProvider(create: (_) => SchoolFeeProvider()),
            ChangeNotifierProvider(create: (_) => AccountingProvider()),
            ChangeNotifierProvider(create: (_) => ExamProvider()),
            ChangeNotifierProvider(create: (_) => SubjectProvider()),
            ChangeNotifierProvider(create: (_) => NoticeProvider()),
            ChangeNotifierProvider(create: (_) => NotificationProvider()),
            ChangeNotifierProvider(create: (_) => TimetableProvider()),
            ChangeNotifierProvider(create: (_) => PromotionProvider()),
            ChangeNotifierProvider(create: (_) => HostelProvider()),
          ],
          child: const AppRoot(),
        ),
      );
    },
    (error, stack) {
      _logApplicationError(error, stack);
      _showApplicationError();
    },
  );
}

Future<void> _logApplicationError(Object error, StackTrace stack) async {
  try {
    final appData = Platform.environment['APPDATA'];
    final root = appData == null || appData.isEmpty
        ? Directory.systemTemp.path
        : appData;
    final directory = Directory(
      '$root${Platform.pathSeparator}CamrodgeSystemSchool${Platform.pathSeparator}logs',
    );
    await directory.create(recursive: true);
    final file = File(
      '${directory.path}${Platform.pathSeparator}app_errors.log',
    );
    await file.writeAsString(
      '${DateTime.now().toIso8601String()}\n$error\n$stack\n\n',
      mode: FileMode.append,
      flush: true,
    );
  } catch (_) {}
}

void _showApplicationError() {
  _scaffoldMessengerKey.currentState?.showSnackBar(
    const SnackBar(content: Text('Something went wrong. Please try again.')),
  );
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppBootstrapService.loadCoreData(context);
    });
  }

  @override
  Widget build(BuildContext context) => const MyApp();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final settingsProvider = context.watch<SchoolSettingsProvider>();
    final settings = settingsProvider.settings;

    final appTitle = settings?.schoolName.isNotEmpty == true
        ? settings!.schoolName
        : 'School Management System';

    return MaterialApp.router(
      scaffoldMessengerKey: _scaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      title: appTitle,
      theme: AppTheme.withSchoolBranding(
        AppTheme.lightTheme,
        settings?.configuration ?? const {},
      ),
      darkTheme: AppTheme.withSchoolBranding(
        AppTheme.darkTheme,
        settings?.configuration ?? const {},
      ),
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      themeAnimationDuration: Duration.zero,
      themeAnimationCurve: Curves.linear,
      routerConfig: AppRouter.router,
      // Performance optimizations
      builder: (context, child) {
        // Disable debug banner in all modes
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.of(context).textScaler.scale(1.0).clamp(0.8, 1.3),
            ),
          ),
          child: child!,
        );
      },
    );
  }
}
