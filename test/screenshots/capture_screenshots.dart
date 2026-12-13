import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Auth
import 'package:nextstep_ai_app/features/auth/ui/screens/forget_password_screen.dart';
import 'package:nextstep_ai_app/features/auth/ui/screens/login_screen.dart';
import 'package:nextstep_ai_app/features/auth/ui/screens/register_screen.dart';
import 'package:nextstep_ai_app/features/auth/ui/screens/terms_screen.dart';

// Student
import 'package:nextstep_ai_app/features/student/ui/screens/assessment_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/chat_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/contact_us_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/help_center_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/major_detail_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/notifications_screen.dart'
    as student_notifications;
import 'package:nextstep_ai_app/features/student/ui/screens/profile_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/rate_app_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/recommendations_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/settings_screen.dart'
    as student_settings;
import 'package:nextstep_ai_app/features/student/ui/screens/share_app_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/student_main_screen.dart';

// University
import 'package:nextstep_ai_app/features/university/ui/screens/add_edit_program_screen.dart';
import 'package:nextstep_ai_app/features/university/ui/screens/manage_faculties_screen.dart';
import 'package:nextstep_ai_app/features/university/ui/screens/university_analytics_screen.dart';
import 'package:nextstep_ai_app/features/university/ui/screens/university_home_screen.dart';
import 'package:nextstep_ai_app/features/university/ui/screens/university_notifications_screen.dart';
import 'package:nextstep_ai_app/features/university/ui/screens/university_profile_screen.dart';
import 'package:nextstep_ai_app/features/university/ui/screens/university_programs_screen.dart';
import 'package:nextstep_ai_app/features/university/ui/screens/university_settings_screen.dart';
import 'package:nextstep_ai_app/features/university/ui/screens/university_students_screen.dart';

// Training Center
import 'package:nextstep_ai_app/features/training_center/ui/screens/TrainingCenterHomeScreen.dart';
import 'package:nextstep_ai_app/features/training_center/ui/screens/center_profile_screen.dart';
import 'package:nextstep_ai_app/features/training_center/ui/screens/help_screen.dart';
import 'package:nextstep_ai_app/features/training_center/ui/screens/instructors_screen.dart';
import 'package:nextstep_ai_app/features/training_center/ui/screens/notifications_screen.dart'
    as tc_notifications;
import 'package:nextstep_ai_app/features/training_center/ui/screens/registration_requests_screen.dart';
import 'package:nextstep_ai_app/features/training_center/ui/screens/settings_screen.dart'
    as tc_settings;
import 'package:nextstep_ai_app/features/training_center/ui/screens/students_screen.dart';
import 'package:nextstep_ai_app/features/training_center/ui/screens/training_programs_screen.dart';
import 'package:nextstep_ai_app/features/training_center/ui/screens/verification_screen.dart';

// Admin
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_add_user_screen.dart';
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_dashboard_screen.dart';
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_llm_usage_screen.dart';
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_notifications_screen.dart';
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_profile_screen.dart';
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_programs_screen.dart';
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_reports_screen.dart';
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_settings_screen.dart';
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_universities_screen.dart';
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_users_screen.dart';

import 'screenshot_harness.dart';

Future<void> _seedInProgress() =>
    ScreenshotHarness.seedAssessment(answeredCount: 4, completed: false);

Future<void> _seedCompleted() =>
    ScreenshotHarness.seedAssessment(answeredCount: 6, completed: true);

const Map<String, dynamic> _sampleMajor = <String, dynamic>{
  'id': 'ai-engineering',
  'name': 'هندسة الذكاء الاصطناعي',
  'university': 'جامعة الملك سعود',
  'category': 'تخصص أكاديمي',
  'match': 98,
  'duration': '4 سنوات',
  'description': 'تخصص عالي الطلب يجمع بين تعلم الآلة وهندسة الأنظمة الذكية.',
};

const List<ThemeMode> _bothThemes = <ThemeMode>[ThemeMode.light, ThemeMode.dark];
const List<ThemeMode> _lightOnly = <ThemeMode>[ThemeMode.light];

/// Add a single [ScreenshotSpec] entry here to include a new screen in the
/// generated UI screenshot bundle.
final List<ScreenshotSpec> screenshotSpecs = <ScreenshotSpec>[
  // ===================== Auth =====================
  ScreenshotSpec(
    name: 'auth_login',
    builder: () => const LoginScreen(),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'auth_register',
    builder: () => const RegisterScreen(),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'auth_forget_password',
    builder: () => const ForgetPasswordScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'auth_terms',
    builder: () => const TermsScreen(),
    themes: _lightOnly,
  ),

  // ===================== Student =====================
  ScreenshotSpec(
    name: 'student_home_4of6',
    builder: () => const StudentMainScreen(),
    beforePump: _seedInProgress,
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'student_home_completed',
    builder: () => const StudentMainScreen(),
    beforePump: _seedCompleted,
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'student_assessment',
    builder: () => const AssessmentScreen(),
    beforePump: _seedInProgress,
    settle: false,
    pumpDuration: const Duration(milliseconds: 700),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'student_recommendations',
    builder: () => const RecommendationsScreen(),
    beforePump: _seedCompleted,
    settle: false,
    pumpDuration: const Duration(milliseconds: 900),
    settleDelay: const Duration(milliseconds: 250),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'student_major_detail',
    builder: () => const MajorDetailScreen(majorData: _sampleMajor),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'student_chat',
    builder: () => const ChatScreen(),
    settle: false,
    pumpDuration: const Duration(milliseconds: 700),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'student_profile',
    builder: () => const ProfileScreen(),
    settle: false,
    pumpDuration: const Duration(milliseconds: 800),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'student_notifications',
    builder: () => const student_notifications.NotificationsScreen(),
    settle: false,
    pumpDuration: const Duration(milliseconds: 900),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'student_settings',
    builder: () => const student_settings.SettingsScreen(),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'student_help_center',
    builder: () => const HelpCenterScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'student_contact_us',
    builder: () => const ContactUsScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'student_rate_app',
    builder: () => const RateAppScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'student_share_app',
    builder: () => const ShareAppScreen(),
    themes: _lightOnly,
  ),

  // ===================== University =====================
  ScreenshotSpec(
    name: 'university_home',
    builder: () => const UniversityHomeScreen(),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'university_programs',
    builder: () => const UniversityProgramsScreen(),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'university_analytics',
    builder: () => const UniversityAnalyticsScreen(),
    settle: false,
    pumpDuration: const Duration(milliseconds: 900),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'university_students',
    builder: () => const UniversityStudentsScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'university_profile',
    builder: () => const UniversityProfileScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'university_settings',
    builder: () => const UniversitySettingsScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'university_notifications',
    builder: () => const UniversityNotificationsScreen(),
    settle: false,
    pumpDuration: const Duration(milliseconds: 1100),
    settleDelay: const Duration(milliseconds: 600),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'university_faculties',
    builder: () => const ManageFacultiesScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'university_add_program',
    builder: () => const AddEditProgramScreen(),
    themes: _lightOnly,
  ),

  // ===================== Training Center =====================
  ScreenshotSpec(
    name: 'training_home',
    builder: () => const TrainingCenterHomeScreen(),
    settle: false,
    pumpDuration: const Duration(milliseconds: 800),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'training_programs',
    builder: () => const TrainingProgramsScreen(),
    settle: false,
    pumpDuration: const Duration(milliseconds: 800),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'training_instructors',
    builder: () => const InstructorsScreen(),
    settle: false,
    pumpDuration: const Duration(milliseconds: 800),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'training_requests',
    builder: () => const RegistrationRequestsScreen(),
    settle: false,
    pumpDuration: const Duration(milliseconds: 800),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'training_students',
    builder: () => const StudentsScreen(),
    settle: false,
    pumpDuration: const Duration(milliseconds: 800),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'training_center_profile',
    builder: () => const CenterProfileScreen(),
    settle: false,
    pumpDuration: const Duration(milliseconds: 800),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'training_notifications',
    builder: () => const tc_notifications.NotificationsScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'training_settings',
    builder: () => const tc_settings.SettingsScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'training_help',
    builder: () => const HelpScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'training_verification',
    builder: () => const VerificationScreen(),
    settle: false,
    pumpDuration: const Duration(milliseconds: 800),
    themes: _lightOnly,
  ),

  // ===================== Admin =====================
  ScreenshotSpec(
    name: 'admin_dashboard',
    builder: () => const AdminDashboardScreen(),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'admin_users',
    builder: () => const AdminUsersScreen(),
    settle: false,
    pumpDuration: const Duration(milliseconds: 900),
    themes: _bothThemes,
  ),
  ScreenshotSpec(
    name: 'admin_universities',
    builder: () => const AdminUniversitiesScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'admin_programs',
    builder: () => const AdminProgramsScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'admin_reports',
    builder: () => const AdminReportsScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'admin_llm_usage',
    builder: () => const AdminLlmUsageScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'admin_notifications',
    builder: () => const AdminNotificationsScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'admin_profile',
    builder: () => const AdminProfileScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'admin_settings',
    builder: () => const AdminSettingsScreen(),
    themes: _lightOnly,
  ),
  ScreenshotSpec(
    name: 'admin_add_user',
    builder: () => const AdminAddUserScreen(),
    themes: _lightOnly,
  ),
];

void main() {
  setUpAll(ScreenshotHarness.setUpAll);
  tearDownAll(ScreenshotHarness.tearDownAll);

  ScreenshotHarness.registerSpecs(screenshotSpecs);
}
