class DatabaseConstants {
  static const String dbName = 'school_erp.db';
  static const int dbVersion = 29;

  // Table Names
  static const String tableUsers = 'users';
  static const String tableStudents = 'students';
  static const String tableParents = 'parents';
  static const String tableTeachers = 'teachers';
  static const String tableClasses = 'classes';
  static const String tableSubjects = 'subjects';
  static const String tableAttendance = 'attendance';
  static const String tableExams = 'exams';
  static const String tableMarks = 'marks';
  static const String tableResults = 'results';
  static const String tableDateSheets = 'date_sheets';
  static const String tableGrades = 'grades';
  static const String tableExamEligibility = 'exam_eligibility';
  static const String tableTimetable = 'timetable';
  static const String tableSeasonTimetablePeriods = 'season_timetable_periods';
  static const String tableSeasonTimetableCells = 'season_timetable_cells';
  static const String tableFees = 'fees';
  static const String tablePayments = 'payments';
  static const String tableFeeSessions = 'fee_sessions';
  static const String tableFeeHeads = 'fee_heads';
  static const String tableFeeStructures = 'fee_structures';
  static const String tableFeeStructureItems = 'fee_structure_items';
  static const String tableStudentFeeOverrides = 'student_fee_overrides';
  static const String tableFeeVouchers = 'fee_vouchers';
  static const String tableFeeVoucherLines = 'fee_voucher_lines';
  static const String tableFeeReceipts = 'fee_receipts';
  static const String tableFeeReceiptAllocations = 'fee_receipt_allocations';
  static const String tableFeeVoucherReversals = 'fee_voucher_reversals';
  static const String tableFeeReceiptReversals = 'fee_receipt_reversals';
  static const String tableFeeReceiptReversalAllocations =
      'fee_receipt_reversal_allocations';
  static const String tableCashbookAccounts = 'cashbook_accounts';
  static const String tableAccountHeads = 'account_heads';
  static const String tableCashbookEntries = 'cashbook_entries';
  static const String tableExpenses = 'expenses';
  static const String tableSalaryPayouts = 'salary_payouts';
  static const String tablePayrollSetup = 'payroll_setup';
  static const String tablePayroll = 'payroll';
  static const String tablePayrollAdjustments = 'payroll_adjustments';
  static const String tablePayrollPayments = 'payroll_payments';
  static const String tableHomework = 'homework';
  static const String tableSyllabusTopics = 'syllabus_topics';
  static const String tableTeacherCriteria = 'teacher_performance_criteria';
  static const String tableTeacherEvaluations = 'teacher_evaluations';
  static const String tableDisciplineIncidents = 'discipline_incidents';
  static const String tableWarningLetters = 'warning_letters';
  static const String tableTasks = 'admin_tasks';
  static const String tableDuties = 'recurring_duties';
  static const String tableAdmissionInquiries = 'admission_inquiries';
  static const String tableInquiryFollowups = 'inquiry_followups';
  static const String tableFamilies = 'families';
  static const String tableAdmissionHistory = 'admission_history';
  static const String tableDeclarations = 'declarations';
  static const String tableStudentDocuments = 'student_documents';
  static const String tableNotices = 'notices';
  static const String tableNotifications = 'notifications';
  static const String tablePromotions = 'promotions';
  static const String tableEvents = 'events';
  static const String tableReminders = 'reminders';
  static const String tableNotificationReads = 'notification_reads';
  static const String tableSettings = 'settings';
  static const String tableLibraryBooks = 'library_books';
  static const String tableBookIssues = 'book_issues';
  static const String tableTransportVehicles = 'transport_vehicles';
  static const String tableStudentTransport = 'student_transport';
  static const String tableVehicleMaintenance = 'vehicle_maintenance';
  static const String tableHostels = 'hostels';
  static const String tableHostelRooms = 'hostel_rooms';
  static const String tableStudentHostel = 'student_hostel';

  // Common Columns
  static const String colId = 'id';
  static const String colCreatedAt = 'created_at';
  static const String colStatus = 'status';

  // Users Columns
  static const String colUserRole = 'role';
  static const String colUserUsername = 'username';
  static const String colUserPassword = 'password';
  static const String colUserEmail = 'email';
  static const String colUserPhone = 'phone';

  // Students Columns
  static const String colStudentStudentId = 'student_id';
  static const String colStudentAdmissionNo = 'admission_no';
  static const String colStudentRollNo = 'roll_no';
  static const String colStudentFirstName = 'first_name';
  static const String colStudentLastName = 'last_name';
  static const String colStudentFatherName = 'father_name';
  static const String colStudentMotherName = 'mother_name';
  static const String colStudentGender = 'gender';
  static const String colStudentDOB = 'date_of_birth';
  static const String colStudentBloodGroup = 'blood_group';
  static const String colStudentClassId = 'class_id';
  static const String colStudentSectionId = 'section_id';
  static const String colStudentParentId = 'parent_id';
  static const String colStudentAdmissionDate = 'admission_date';
  static const String colStudentFeeStatus = 'fee_status';
  static const String colStudentPhone = 'student_phone';
  static const String colStudentEmail = 'student_email';
  static const String colStudentAddress = 'address';
  static const String colStudentMobileNo = 'mobile_no';
  static const String colStudentDobWords = 'date_of_birth_words';
  static const String colStudentFormB = 'student_form_b';
  static const String colStudentCast = 'student_cast';
  static const String colStudentReligion = 'religion';
  static const String colStudentNationality = 'nationality';
  static const String colStudentWhatsappNo = 'whatsapp_no';
  static const String colStudentGuardianName = 'guardian_name';
  static const String colStudentFatherAliveStatus = 'father_alive_status';
  static const String colStudentFatherOccupation = 'father_occupation';
  static const String colStudentFatherNic = 'father_nic';
  static const String colStudentDependentsCount = 'dependents_count';
  static const String colStudentMohalla = 'mohalla';
  static const String colStudentVillage = 'village';
  static const String colStudentPostOffice = 'post_office';
  static const String colStudentTehsil = 'tehsil';
  static const String colStudentDistrict = 'district';
  static const String colStudentZipCode = 'zip_code';

  // Parents Columns
  static const String colParentParentId = 'parent_id';
  static const String colParentFatherName = 'father_name';
  static const String colParentMotherName = 'mother_name';
  static const String colParentPhone = 'phone';
  static const String colParentEmail = 'email';
  static const String colParentOccupation = 'occupation';
  static const String colParentAddress = 'address';
  static const String colParentEmergencyContact = 'emergency_contact';

  // Teachers Columns
  static const String colTeacherTeacherId = 'teacher_id';
  static const String colTeacherEmployeeId = 'employee_id';
  static const String colTeacherName = 'name';
  static const String colTeacherEmail = 'email';
  static const String colTeacherPhone = 'phone';
  static const String colTeacherQualification = 'qualification';
  static const String colTeacherDesignation = 'designation';
  static const String colTeacherJoiningDate = 'joining_date';
  static const String colTeacherSalary = 'salary';
  static const String colTeacherAddress = 'address';

  // Classes Columns
  static const String colClassName = 'class_name';
  static const String colClassSection = 'section';
  static const String colClassTeacher = 'class_teacher';
  static const String colClassRoomNo = 'room_no';
  static const String colClassCapacity = 'capacity';

  // Subjects Columns
  static const String colSubjectCode = 'subject_code';
  static const String colSubjectName = 'subject_name';
  static const String colSubjectClassId = 'class_id';
  static const String colSubjectTeacherId = 'teacher_id';
  static const String colSubjectTotalMarks = 'total_marks';

  // Attendance Columns
  static const String colAttendanceStudentId = 'student_id';
  static const String colAttendanceClassId = 'class_id';
  static const String colAttendanceDate = 'date';
  static const String colAttendanceStatus = 'status';

  // Exams Columns
  static const String colExamName = 'exam_name';
  static const String colExamType = 'exam_type';
  static const String colExamClassId = 'class_id';
  static const String colExamSubjectId = 'subject_id';
  static const String colExamStartDate = 'start_date';
  static const String colExamEndDate = 'end_date';
  static const String colExamTotalMarks = 'total_marks';
  static const String colExamPassingMarks = 'passing_marks';

  // Date Sheets Columns
  static const String colDateSheetExamId = 'exam_id';
  static const String colDateSheetSubjectId = 'subject_id';
  static const String colDateSheetDate = 'exam_date';
  static const String colDateSheetStartTime = 'start_time';
  static const String colDateSheetEndTime = 'end_time';
  static const String colDateSheetRoomNo = 'room_no';
  static const String colDateSheetInvigilator = 'invigilator';

  // Grades Columns
  static const String colGradeName = 'grade_name';
  static const String colGradeMinPercentage = 'min_percentage';
  static const String colGradeMaxPercentage = 'max_percentage';
  static const String colGradePoint = 'grade_point';
  static const String colGradeRemarks = 'remarks';

  // Exam Eligibility Columns
  static const String colEligibilityExamId = 'exam_id';
  static const String colEligibilityStudentId = 'student_id';
  static const String colEligibilityIsEligible = 'is_eligible';
  static const String colEligibilityReason = 'reason';

  // Marks Columns
  static const String colMarksStudentId = 'student_id';
  static const String colMarksExamId = 'exam_id';
  static const String colMarksSubjectId = 'subject_id';
  static const String colMarksObtainedMarks = 'obtained_marks';
  static const String colMarksTotalMarks = 'total_marks';
  static const String colMarksGrade = 'grade';
  static const String colMarksRemarks = 'remarks';

  // Results Columns
  static const String colResultStudentId = 'student_id';
  static const String colResultExamId = 'exam_id';
  static const String colResultClassId = 'class_id';
  static const String colResultSectionId = 'section_id';
  static const String colResultTotalObtained = 'total_obtained';
  static const String colResultTotalMarks = 'total_marks';
  static const String colResultPercentage = 'percentage';
  static const String colResultGrade = 'grade';
  static const String colResultGPA = 'GPA';
  static const String colResultRank = 'rank';
  static const String colResultPosition = 'position';
  static const String colResultStatus = 'result_status';
  static const String colResultRemarks = 'remarks';
  static const String colResultUpdatedDate = 'updated_date';

  // Timetable Columns
  static const String colTimetableClassId = 'class_id';
  static const String colTimetableSubjectId = 'subject_id';
  static const String colTimetableTeacherId = 'teacher_id';
  static const String colTimetableDay = 'day';
  static const String colTimetableStartTime = 'start_time';
  static const String colTimetableEndTime = 'end_time';
  static const String colTimetableRoomNo = 'room_no';
  static const String colTimetableSeason = 'season';

  // Fees Columns
  static const String colFeeStudentId = 'student_id';
  static const String colFeeType = 'fee_type';
  static const String colFeeAmount = 'amount';
  static const String colFeeDueDate = 'due_date';
  static const String colFeePaymentDate = 'payment_date';
  static const String colFeePaymentStatus = 'payment_status';
  static const String colFeeVoucherMonth = 'voucher_month';

  // Payments Columns
  static const String colPaymentFeeId = 'fee_id';
  static const String colPaymentStudentId = 'student_id';
  static const String colPaymentAmount = 'amount';
  static const String colPaymentMethod = 'payment_method';
  static const String colPaymentReference = 'reference';
  static const String colPaymentRemarks = 'remarks';
  static const String colPaymentReceivedBy = 'received_by';
  static const String colPaymentDate = 'payment_date';
  static const String colPaymentIsVoided = 'is_voided';
  static const String colPaymentVoidedAt = 'voided_at';
  static const String colPaymentVoidReason = 'void_reason';
  static const String colFeeDiscountAmount = 'discount_amount';

  // Salary Payouts Columns
  static const String colSalaryPayoutTeacherId = 'teacher_id';
  static const String colSalaryPayoutAmount = 'amount';
  static const String colSalaryPayoutMonth = 'month';
  static const String colSalaryPayoutPaymentDate = 'payment_date';
  static const String colSalaryPayoutStatus = 'status';
  static const String colSalaryPayoutMethod = 'payment_method';
  static const String colSalaryPayoutReference = 'reference';
  static const String colSalaryPayoutRemarks = 'remarks';

  // Warning Letters Columns
  static const String colWarningStudentId = 'student_id';
  static const String colWarningSubject = 'subject';
  static const String colWarningContent = 'content';
  static const String colWarningOverdueAmount = 'overdue_amount';
  static const String colWarningGeneratedDate = 'generated_date';

  // Notices Columns
  static const String colNoticeTitle = 'title';
  static const String colNoticeDescription = 'description';
  static const String colNoticeCategory = 'category';
  static const String colNoticeCreatedBy = 'created_by';
  static const String colNoticeCreatedDate = 'created_date';

  // Notifications Columns
  static const String colNotificationTitle = 'title';
  static const String colNotificationDescription = 'description';
  static const String colNotificationCategory = 'category';
  static const String colNotificationTargetUsers = 'target_users';
  static const String colNotificationPriority = 'priority';
  static const String colNotificationExpiryDate = 'expiry_date';
  static const String colNotificationCreatedBy = 'created_by';
  static const String colNotificationCreatedDate = 'created_date';

  // Notification Reads Columns
  static const String colReadNotificationId = 'notification_id';
  static const String colReadUserId = 'user_id';
  static const String colReadDate = 'read_date';

  // Reminders Columns
  static const String colReminderTitle = 'title';
  static const String colReminderDescription = 'description';
  static const String colReminderDate = 'reminder_date';
  static const String colReminderTime = 'reminder_time';
  static const String colReminderType = 'reminder_type';
  static const String colReminderPriority = 'priority';
  static const String colReminderAssignedUser = 'assigned_user';
  static const String colReminderIsCompleted = 'is_completed';

  // Promotions Columns
  static const String colPromotionStudentId = 'student_id';
  static const String colPromotionOldClass = 'old_class';
  static const String colPromotionNewClass = 'new_class';
  static const String colPromotionOldClassId = 'old_class_id';
  static const String colPromotionNewClassId = 'new_class_id';
  static const String colPromotionDate = 'promoted_date';
  static const String colPromotionBy = 'promoted_by';

  // Events Columns
  static const String colEventTitle = 'title';
  static const String colEventDescription = 'description';
  static const String colEventDate = 'event_date';
  static const String colEventType = 'event_type';

  // Settings Columns
  static const String colSettingsSchoolName = 'school_name';
  static const String colSettingsSchoolAddress = 'school_address';
  static const String colSettingsSchoolPhone = 'school_phone';
  static const String colSettingsSchoolEmail = 'school_email';
  static const String colSettingsSchoolWebsite = 'school_website';
  static const String colSettingsPrincipalName = 'principal_name';
  static const String colSettingsSchoolMotto = 'school_motto';
  static const String colSettingsRegistrationNo = 'registration_no';
  static const String colSettingsAcademicSession = 'academic_session';
  static const String colSettingsLogoPath = 'logo_path';
  static const String colSettingsStampPath = 'stamp_path';
  static const String colSettingsExamPassPercentage = 'exam_pass_percentage';
  static const String colSettingsConfigurationJson = 'configuration_json';

  // Library Book Columns
  static const String colBookTitle = 'title';
  static const String colBookAuthor = 'author';
  static const String colBookISBN = 'isbn';
  static const String colBookQuantity = 'quantity';
  static const String colBookAvailableQuantity = 'available_quantity';
  static const String colBookCategory = 'category';
  static const String colBookCreatedAt = 'created_at';

  // Book Issue Columns
  static const String colIssueBookId = 'book_id';
  static const String colIssueStudentId = 'student_id';
  static const String colIssueStudentName = 'student_name';
  static const String colIssueDate = 'issue_date';
  static const String colIssueDueDate = 'due_date';
  static const String colIssueReturnDate = 'return_date';
  static const String colIssueStatus = 'status';
  static const String colIssueFine = 'fine';

  // Transport Vehicle Columns
  static const String colVehicleNumber = 'vehicle_number';
  static const String colVehicleName = 'vehicle_name';
  static const String colVehicleType = 'vehicle_type';
  static const String colVehicleDriverName = 'driver_name';
  static const String colVehicleDriverPhone = 'driver_phone';
  static const String colVehicleCapacity = 'capacity';
  static const String colVehicleRoute = 'route';
  static const String colVehicleStatus = 'status';

  // Student Transport Columns
  static const String colStudentTransportStudentId = 'student_id';
  static const String colStudentTransportVehicleId = 'vehicle_id';
  static const String colStudentTransportStartDate = 'start_date';
  static const String colStudentTransportEndDate = 'end_date';
  static const String colStudentTransportStatus = 'status';

  // Vehicle Maintenance Columns
  static const String colMaintenanceVehicleId = 'vehicle_id';
  static const String colMaintenanceDate = 'maintenance_date';
  static const String colMaintenanceType = 'maintenance_type';
  static const String colMaintenanceCost = 'cost';
  static const String colMaintenanceDescription = 'description';
  static const String colMaintenancePerformedBy = 'performed_by';

  // Hostel Columns
  static const String colHostelName = 'name';
  static const String colHostelType = 'type';
  static const String colHostelAddress = 'address';
  static const String colHostelWardenName = 'warden_name';
  static const String colHostelWardenPhone = 'warden_phone';
  static const String colHostelTotalRooms = 'total_rooms';

  // Hostel Room Columns
  static const String colRoomHostelId = 'hostel_id';
  static const String colRoomNumber = 'room_number';
  static const String colRoomType = 'room_type';
  static const String colRoomCapacity = 'capacity';
  static const String colRoomOccupiedBeds = 'occupied_beds';
  static const String colRoomFeePerMonth = 'fee_per_month';

  // Student Hostel Columns
  static const String colStudentHostelStudentId = 'student_id';
  static const String colStudentHostelRoomId = 'room_id';
  static const String colStudentHostelStartDate = 'start_date';
  static const String colStudentHostelEndDate = 'end_date';
}
