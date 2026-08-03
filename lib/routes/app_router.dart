import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/role_selection_screen.dart';
import '../screens/home_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/administrator_screen.dart';
import '../screens/accounting_screen.dart';
import '../screens/attendance_screen.dart';
import '../screens/examination_screen.dart';
import '../screens/notification_screen.dart';
import '../screens/reminder_screen.dart';
import '../screens/transport_routes_screen.dart';
import '../screens/library_books_screen.dart';
import '../screens/hostel/hostel_management_screen.dart';
import '../screens/timetable_screen.dart';
import '../screens/project_settings_screen.dart';
import '../screens/admin/add_subject_screen.dart';
import '../screens/students/student_management_screen.dart';
import '../screens/students/student_form_screen.dart';
import '../screens/teachers/teacher_management_screen.dart';
import '../screens/teachers/teacher_form_screen.dart';
import '../screens/classes/class_management_screen.dart';
import '../screens/classes/class_form_screen.dart';
import '../screens/fees/fee_management_screen.dart';
import '../screens/fees/fee_form_screen.dart';
import '../screens/admin/add_timetable_screen.dart';
import '../screens/admin/add_event_screen.dart';
import '../screens/admin/add_staff_screen.dart';
import '../screens/admin/add_exam_screen.dart';
import '../screens/admin/add_attendance_screen.dart';
import '../screens/admin/add_notice_screen.dart';
import '../screens/admin/add_result_screen.dart';
import '../screens/admin/add_hostel_screen.dart';
import '../screens/admin/add_library_book_screen.dart';
import '../screens/admin/add_transport_vehicle_screen.dart';
import '../screens/accounting/record_payment_screen.dart';
import '../screens/accounting/monthly_fee_receipt_screen.dart';
import '../screens/accounting/student_dues_screen.dart';
import '../screens/accounting/salary_dashboard_screen.dart';
import '../screens/accounting/manage_salary_records_screen.dart';
import '../screens/accounting/warning_letter_screen.dart';
import '../screens/examination/exam_management_screen.dart';
import '../screens/examination/marks_entry_screen.dart';
import '../screens/examination/dmc_generator_screen.dart';
import '../screens/examination/promotion_screen.dart';
import '../screens/examination/date_sheet_screen.dart';
import '../screens/examination/position_holders_screen.dart';
import '../screens/examination/attendance_sheet_screen.dart';
import '../screens/examination/exam_grading_screen.dart';
import '../screens/examination/subject_management_screen.dart';
import '../screens/examination/exclusion_inclusion_screen.dart';
import '../screens/examination/result_summary_screen.dart';
import '../screens/examination/blank_award_list_screen.dart';
import '../screens/examination/roll_no_slip_screen.dart';
import '../screens/examination/monthly_test_screen.dart';
import '../screens/examination/test_marks_entry_screen.dart';
import '../screens/examination/associate_subject_screen.dart';
import '../screens/examination/promotion_history_screen.dart';
// Student Portal Screens
import '../screens/student/student_dashboard_screen.dart';
import '../screens/student/student_timetable_screen.dart';
import '../screens/student/student_grades_screen.dart';
import '../screens/student/student_attendance_screen.dart';
import '../screens/student/student_notices_screen.dart';
import '../screens/student/student_profile_screen.dart';
// Teacher Portal Screens
import '../screens/teacher/teacher_dashboard_screen.dart';
import '../screens/teacher/teacher_attendance_screen.dart';
// Parent Portal Screens
import '../screens/parent/parent_dashboard_screen.dart';
import '../screens/parent/parent_attendance_screen.dart';
import '../screens/parent/parent_grades_screen.dart';
import '../screens/parent/parent_fees_screen.dart';
import '../screens/parent/parent_reports_screen.dart';
import '../screens/parent/parent_notices_screen.dart';
import '../screens/parent/parent_timetable_screen.dart';
import '../screens/parent/parent_profile_screen.dart';
import '../screens/examination/examination_dashboard_screen.dart';
import '../screens/placeholder_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static Page<void> _buildPageWithTransition<T>({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.02, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  static final GoRouter router = GoRouter(
    initialLocation: '/role-selection',
    navigatorKey: _rootNavigatorKey,
    routes: [
      GoRoute(
        path: '/role-selection',
        pageBuilder: (context, state) => _buildPageWithTransition(
          state: state,
          child: const RoleSelectionScreen(),
        ),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return HomeScreen(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/students',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: StudentManagementScreen(
                fromAdministrator:
                    state.uri.queryParameters['from'] == 'administrator',
              ),
            ),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: StudentFormScreen(
                    fromAdministrator:
                        state.uri.queryParameters['from'] == 'administrator',
                  ),
                ),
              ),
              GoRoute(
                path: 'edit/:id',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: StudentFormScreen(
                    studentId: int.parse(state.pathParameters['id']!),
                    fromAdministrator:
                        state.uri.queryParameters['from'] == 'administrator',
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/teachers',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: TeacherManagementScreen(
                fromAdministrator:
                    state.uri.queryParameters['from'] == 'administrator',
              ),
            ),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: TeacherFormScreen(
                    fromAdministrator:
                        state.uri.queryParameters['from'] == 'administrator',
                  ),
                ),
              ),
              GoRoute(
                path: 'edit/:id',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: TeacherFormScreen(
                    teacherId: int.parse(state.pathParameters['id']!),
                    fromAdministrator:
                        state.uri.queryParameters['from'] == 'administrator',
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/classes',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: ClassManagementScreen(
                fromAdministrator:
                    state.uri.queryParameters['from'] == 'administrator',
              ),
            ),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: ClassFormScreen(
                    fromAdministrator:
                        state.uri.queryParameters['from'] == 'administrator',
                  ),
                ),
              ),
              GoRoute(
                path: 'edit/:id',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: ClassFormScreen(
                    classId: int.parse(state.pathParameters['id']!),
                    fromAdministrator:
                        state.uri.queryParameters['from'] == 'administrator',
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/fees',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const FeeManagementScreen(),
            ),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: FeeFormScreen(
                    fromAdministrator:
                        state.uri.queryParameters['from'] == 'administrator',
                  ),
                ),
              ),
              GoRoute(
                path: 'edit/:id',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: FeeFormScreen(
                    feeId: int.parse(state.pathParameters['id']!),
                    fromAdministrator:
                        state.uri.queryParameters['from'] == 'administrator',
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/administrator',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const AdministratorScreen(),
            ),
            routes: [
              GoRoute(
                path: 'add-teacher',
                redirect: (context, state) =>
                    '/teachers/add?from=administrator',
              ),
              GoRoute(
                path: 'add-student',
                redirect: (context, state) =>
                    '/students/add?from=administrator',
              ),
              GoRoute(
                path: 'student-list',
                redirect: (context, state) =>
                    '/students?from=administrator',
              ),
              GoRoute(
                path: 'add-class',
                redirect: (context, state) =>
                    '/classes/add?from=administrator',
              ),
              GoRoute(
                path: 'add-subject',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const AddSubjectScreen(),
                ),
              ),
              GoRoute(
                path: 'add-staff',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const AddStaffScreen(),
                ),
              ),
              GoRoute(
                path: 'add-exam',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const AddExamScreen(),
                ),
              ),
              GoRoute(
                path: 'add-result',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const AddResultScreen(),
                ),
              ),
              GoRoute(
                path: 'add-fee',
                redirect: (context, state) =>
                    '/fees/add?from=administrator',
              ),
              GoRoute(
                path: 'add-timetable',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const AddTimetableScreen(),
                ),
              ),
              GoRoute(
                path: 'add-attendance',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const AddAttendanceScreen(),
                ),
              ),
              GoRoute(
                path: 'add-notice',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const AddNoticeScreen(),
                ),
              ),
              GoRoute(
                path: 'add-event',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const AddEventScreen(),
                ),
              ),
              GoRoute(
                path: 'add-library',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const AddLibraryBookScreen(),
                ),
              ),
              GoRoute(
                path: 'add-transport',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const AddTransportVehicleScreen(),
                ),
              ),
              GoRoute(
                path: 'add-hostel',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const AddHostelScreen(),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/accounting',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const AccountingScreen(),
            ),
            routes: [
              GoRoute(
                path: 'record-payment',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const RecordPaymentScreen(),
                ),
              ),
              GoRoute(
                path: 'monthly-fee-receipt',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const MonthlyFeeReceiptScreen(),
                ),
              ),
              GoRoute(
                path: 'student-dues',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const StudentDuesScreen(),
                ),
              ),
              GoRoute(
                path: 'salary',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const SalaryDashboardScreen(),
                ),
              ),
              GoRoute(
                path: 'manage-salary',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const ManageSalaryRecordsScreen(),
                ),
              ),
              GoRoute(
                path: 'warning-letter',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const WarningLetterScreen(),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/attendance',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const AttendanceScreen(),
            ),
          ),
          GoRoute(
            path: '/examination',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const ExaminationScreen(),
            ),
            routes: [
              GoRoute(
                path: 'dashboard',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const ExaminationDashboardScreen(),
                ),
              ),
              GoRoute(
                path: 'examinations',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const ExamManagementScreen(),
                ),
              ),
              GoRoute(
                path: 'classes',
                redirect: (context, state) => '/classes',
              ),
              GoRoute(
                path: 'dmc',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const DmcGeneratorScreen(),
                ),
              ),
              GoRoute(
                path: 'promotion',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const PromotionScreen(),
                ),
              ),
              GoRoute(
                path: 'position_holder',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const PositionHoldersScreen(),
                ),
              ),
              GoRoute(
                path: 'exclude_students',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const ExclusionInclusionScreen(isExclusion: true),
                ),
              ),
              GoRoute(
                path: 'blank_award',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const BlankAwardListScreen(),
                ),
              ),
              GoRoute(
                path: 'marks',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const MarksEntryScreen(),
                ),
              ),
              GoRoute(
                path: 'subjects',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const SubjectManagementScreen(),
                ),
              ),
              GoRoute(
                path: 'result_summary',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const ResultSummaryScreen(),
                ),
              ),
              GoRoute(
                path: 'view_promotions',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const PromotionHistoryScreen(),
                ),
              ),
              GoRoute(
                path: 'roll_slip',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const RollNoSlipScreen(),
                ),
              ),
              GoRoute(
                path: 'include_students',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const ExclusionInclusionScreen(isExclusion: false),
                ),
              ),
              GoRoute(
                path: 'associate_subject',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const AssociateSubjectScreen(),
                ),
              ),
              GoRoute(
                path: 'attendance_sheet',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const ExamAttendanceSheetScreen(),
                ),
              ),
              GoRoute(
                path: 'exam_grading',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const ExamGradingScreen(),
                ),
              ),
              GoRoute(
                path: 'date_sheet',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const DateSheetScreen(),
                ),
              ),
              GoRoute(
                path: 'exclude_subject',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const PlaceholderScreen(title: 'Exclude Subject'),
                ),
              ),
              GoRoute(
                path: 'monthly_test',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const MonthlyTestScreen(),
                ),
              ),
              GoRoute(
                path: 'test_marks',
                pageBuilder: (context, state) => _buildPageWithTransition(
                  state: state,
                  child: const TestMarksEntryScreen(),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/notification',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const NotificationScreen(),
            ),
          ),
          GoRoute(
            path: '/reminder',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const ReminderScreen(),
            ),
          ),
          GoRoute(
            path: '/transport',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: TransportRoutesScreen(
                fromAdministrator:
                    state.uri.queryParameters['from'] == 'administrator',
              ),
            ),
          ),
          GoRoute(
            path: '/hostel',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: HostelManagementScreen(
                fromAdministrator:
                    state.uri.queryParameters['from'] == 'administrator',
              ),
            ),
          ),
          GoRoute(
            path: '/library',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: LibraryBooksScreen(
                fromAdministrator:
                    state.uri.queryParameters['from'] == 'administrator',
              ),
            ),
          ),
          GoRoute(
            path: '/timetable',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const TimetableScreen(),
            ),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const ProjectSettingsScreen(),
            ),
          ),
          // Student Portal Routes
          GoRoute(
            path: '/student-dashboard',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const StudentDashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/student-timetable',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const StudentTimetableScreen(),
            ),
          ),
          GoRoute(
            path: '/student-grades',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const StudentGradesScreen(),
            ),
          ),
          GoRoute(
            path: '/student-attendance',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const StudentAttendanceScreen(),
            ),
          ),
          GoRoute(
            path: '/student-notices',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const StudentNoticesScreen(),
            ),
          ),
          GoRoute(
            path: '/student-profile',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const StudentProfileScreen(),
            ),
          ),
          // Teacher Portal Routes
          GoRoute(
            path: '/teacher-dashboard',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const TeacherDashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/teacher-attendance',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const TeacherAttendanceScreen(),
            ),
          ),
          // Parent Portal Routes
          GoRoute(
            path: '/parent-dashboard',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const ParentDashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/parent-attendance',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const ParentAttendanceScreen(),
            ),
          ),
          GoRoute(
            path: '/parent-grades',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const ParentGradesScreen(),
            ),
          ),
          GoRoute(
            path: '/parent-fees',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const ParentFeesScreen(),
            ),
          ),
          GoRoute(
            path: '/parent-reports',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const ParentReportsScreen(),
            ),
          ),
          GoRoute(
            path: '/parent-notices',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const ParentNoticesScreen(),
            ),
          ),
          GoRoute(
            path: '/parent-timetable',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const ParentTimetableScreen(),
            ),
          ),
          GoRoute(
            path: '/parent-profile',
            pageBuilder: (context, state) => _buildPageWithTransition(
              state: state,
              child: const ParentProfileScreen(),
            ),
          ),
        ],
      ),
    ],
  );
}
