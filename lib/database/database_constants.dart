class DatabaseConstants {
  static const String dbName = 'school_erp.db';
  static const int dbVersion = 2;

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
  static const String tableTimetable = 'timetable';
  static const String tableFees = 'fees';
  static const String tablePayments = 'payments';
  static const String tableSalaryPayouts = 'salary_payouts';
  static const String tableWarningLetters = 'warning_letters';
  static const String tableNotices = 'notices';
  static const String tableNotifications = 'notifications';
  static const String tablePromotions = 'promotions';
  static const String tableEvents = 'events';
  static const String tableSettings = 'settings';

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
  static const String colExamStartDate = 'start_date';
  static const String colExamEndDate = 'end_date';
  static const String colExamTotalMarks = 'total_marks';
  static const String colExamPassingMarks = 'passing_marks';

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
  static const String colResultTotalObtained = 'total_obtained';
  static const String colResultTotalMarks = 'total_marks';
  static const String colResultPercentage = 'percentage';
  static const String colResultGrade = 'grade';
  static const String colResultGPA = 'GPA';
  static const String colResultRank = 'rank';
  static const String colResultStatus = 'result_status';

  // Timetable Columns
  static const String colTimetableClassId = 'class_id';
  static const String colTimetableSubjectId = 'subject_id';
  static const String colTimetableTeacherId = 'teacher_id';
  static const String colTimetableDay = 'day';
  static const String colTimetableStartTime = 'start_time';
  static const String colTimetableEndTime = 'end_time';
  static const String colTimetableRoomNo = 'room_no';

  // Fees Columns
  static const String colFeeStudentId = 'student_id';
  static const String colFeeType = 'fee_type';
  static const String colFeeAmount = 'amount';
  static const String colFeeDueDate = 'due_date';
  static const String colFeePaymentDate = 'payment_date';
  static const String colFeePaymentStatus = 'payment_status';

  // Payments Columns
  static const String colPaymentFeeId = 'fee_id';
  static const String colPaymentStudentId = 'student_id';
  static const String colPaymentAmount = 'amount';
  static const String colPaymentMethod = 'payment_method';
  static const String colPaymentReference = 'reference';
  static const String colPaymentRemarks = 'remarks';
  static const String colPaymentReceivedBy = 'received_by';
  static const String colPaymentDate = 'payment_date';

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
  static const String colNotificationUserId = 'user_id';
  static const String colNotificationTitle = 'title';
  static const String colNotificationMessage = 'message';
  static const String colNotificationType = 'type';
  static const String colNotificationIsRead = 'is_read';

  // Promotions Columns
  static const String colPromotionStudentId = 'student_id';
  static const String colPromotionOldClass = 'old_class';
  static const String colPromotionNewClass = 'new_class';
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
  static const String colSettingsPrincipalName = 'principal_name';
  static const String colSettingsLogoPath = 'logo_path';
}
