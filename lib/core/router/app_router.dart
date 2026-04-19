import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ai_career_guide/core/services/supabase_service.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

import '../../features/directory/presentation/screens/directory_screen.dart';
import '../../features/onboarding/presentation/screens/index_one_screen.dart';
import '../../features/onboarding/presentation/screens/basic_info_screen.dart';
import '../../features/main_app/presentation/screens/main_wrapper_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/edit_profile_screen.dart';
import '../../features/settings/presentation/screens/privacy_controls_screen.dart';
import '../../features/roadmap/presentation/screens/roadmap_screen.dart';
import '../../features/bot/presentation/screens/bot_screen.dart';
import '../../features/bot/presentation/screens/career_insight_screen.dart';
import '../../features/bot/presentation/screens/sop_assistant_screen.dart';
import '../../features/bot/domain/entities/chat_message.dart';
import '../../features/exams/presentation/screens/exam_list_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/forms/add_exam_form.dart';
import '../../features/admin/presentation/screens/forms/add_course_form.dart';
import '../../features/admin/presentation/screens/forms/add_college_form.dart';
import '../../features/admin/presentation/screens/bulk_upload_screen.dart';
import '../../features/recommendation/presentation/screens/quiz_intro_screen.dart';
import '../../features/recommendation/presentation/screens/quiz_screen.dart';
import '../../features/recommendation/presentation/screens/quiz_result_screen.dart';
import '../../features/recommendation/presentation/screens/quiz_history_screen.dart';
import '../../features/recommendation/presentation/screens/quiz_comparison_screen.dart';
import '../../features/recommendation/domain/entities/quiz_result.dart';
import '../../features/directory/presentation/screens/college_detail_screen.dart';
import '../../features/directory/presentation/screens/course_detail_screen.dart';
import '../../features/directory/presentation/screens/comparison_screen.dart';
import '../../features/directory/domain/entities/college_entity.dart';
import '../../features/directory/domain/entities/course_entity.dart';
import '../../features/exams/presentation/screens/exam_detail_screen.dart';
import '../../features/exams/domain/entities/exam_entity.dart';
import '../../features/home/presentation/screens/notification_screen.dart';
import '../../features/tools/presentation/screens/resume_analyzer_screen.dart';
import '../../features/tools/presentation/screens/interview_prep_screen.dart';
import '../../features/tools/presentation/screens/shortlist_generator_screen.dart';
import '../../features/tools/presentation/screens/scholarship_screen.dart';
import '../../features/tools/presentation/screens/smart_notes_screen.dart';
import '../../features/tools/presentation/screens/mood_mirror_screen.dart';
import '../../features/tools/presentation/screens/resource_vault_screen.dart';

import '../../features/exams/presentation/screens/eligibility_checker_screen.dart';
import '../../features/counselor/presentation/screens/counselor_dashboard_screen.dart';
import '../../features/counselor/presentation/screens/student_session_view.dart';
import '../../features/counselor/presentation/screens/select_counselor_screen.dart';
import '../../features/counselor/presentation/screens/counselor_details_screen.dart';
import '../../features/counselor/presentation/screens/my_appointments_screen.dart';
import '../../features/auth/domain/entities/user_entity.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authStream = ref.watch(authStateChangesProvider.stream);
  
  return GoRouter(
    initialLocation: '/index-one',
    refreshListenable: GoRouterRefreshStream(authStream),
    redirect: (context, state) {
      final authState = ref.read(authStateChangesProvider);
      final user = authState.value;
      
      // Check for sessions synchronously
      final firebaseUser = FirebaseAuth.instance.currentUser;
      final supabaseUser = SupabaseService.client.auth.currentUser;
      final isLoggedIn = user != null || firebaseUser != null || supabaseUser != null;
      
      final path = state.uri.path;
      final isLogin = path == '/login';
      final isRegister = path == '/register';
      final isSplash = path == '/';
      final isIndexOne = path == '/index-one';
      final isForgot = path == '/forgot-password';
      
      // If auth system is still loading the profile doc, wait
      if (authState.isLoading) return null;

      // Handle Errors (e.g., Database Mismatch)
      // If we encounter an error fetching the profile, we should NOT hang on Splash.
      if (authState.hasError) {
        if (isSplash || isIndexOne) return '/login'; // Move to login to try again
        return null;
      }

      // Handle Restoring Session (Authenticating State)
      if ((firebaseUser != null || supabaseUser != null) && user == null) {
        if (isLogin || isRegister || isForgot) return null;
        if (isSplash) return null;
        return '/'; 
      }

      // If logged in...
      if (isLoggedIn) {
        // Redirection based on role
        if (user != null && user.role == 'admin') {
          if (isSplash || isLogin || isRegister || isIndexOne || isForgot) {
             return '/admin';
          }
          return null;
        }

        if (user != null && user.role == 'counselor') {
          if (isSplash || isLogin || isRegister || isIndexOne || isForgot) {
             return '/counselor';
          }
          return null;
        }

        // Student Redirection
        if (isSplash || isRegister || isIndexOne || isForgot || isLogin || path == '/basic-info') {
          if (user?.hasCompletedOnboarding == true) {
            return '/main';
          } else {
            if (path == '/basic-info') return null;
            return '/basic-info'; 
          }
        }
        return null; 
      }

      // If NOT logged in (No session at all)
      if (!isLoggedIn) {
        if (isIndexOne || isLogin || isRegister || isForgot) {
          return null;
        }
        return '/index-one';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const IndexOneScreen(),
      ),
      GoRoute(
        path: '/index-one',
        builder: (context, state) => const IndexOneScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/basic-info',
        builder: (context, state) => const BasicInfoScreen(),
      ),
      
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainWrapperScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/main',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'directory',
                    builder: (context, state) => const DirectoryScreen(),
                    routes: [
                       GoRoute(
                        path: 'college-details',
                        builder: (context, state) {
                          final college = state.extra as CollegeEntity;
                          return CollegeDetailScreen(college: college);
                        },
                      ),
                      GoRoute(
                        path: 'course-details',
                        builder: (context, state) {
                          final course = state.extra as CourseEntity;
                          return CourseDetailScreen(course: course);
                        },
                      ),
                      GoRoute(
                        path: 'comparison',
                        builder: (context, state) {
                          final courses = state.extra as List<CourseEntity>;
                          return ComparisonScreen(courses: courses);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/roadmap',
                builder: (context, state) => const RoadmapScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bot',
                builder: (context, state) => const BotScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/exams',
        builder: (context, state) => const ExamListScreen(),
        routes: [
          GoRoute(
            path: 'details',
            builder: (context, state) {
              final exam = state.extra as EntranceExam;
              return ExamDetailScreen(exam: exam);
            },
          ),
          GoRoute(
            path: 'eligibility',
            builder: (context, state) {
              final exam = state.extra as EntranceExam;
              return EligibilityCheckerScreen(exam: exam);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardScreen(),
        routes: [
          GoRoute(
            path: 'add-exam',
            builder: (context, state) => const AddExamForm(),
          ),
          GoRoute(
            path: 'add-course',
            builder: (context, state) => const AddCourseForm(),
          ),
          GoRoute(
            path: 'add-college',
            builder: (context, state) => const AddCollegeForm(),
          ),
          GoRoute(
            path: 'bulk-upload',
            builder: (context, state) => const BulkUploadScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/select-counselor',
        builder: (context, state) => const SelectCounselorScreen(),
      ),
      GoRoute(
        path: '/counselor-details',
        builder: (context, state) {
          final counselor = state.extra as UserEntity;
          return CounselorDetailsScreen(counselor: counselor);
        },
      ),
      GoRoute(
        path: '/my-appointments',
        builder: (context, state) => const MyAppointmentsScreen(),
      ),
      GoRoute(
        path: '/counselor',
        builder: (context, state) => const CounselorDashboardScreen(),
        routes: [
          GoRoute(
            path: 'session',
            builder: (context, state) {
              final extra = state.extra as Map<String, String>;
              return CounselorSessionView(
                userId: extra['userId']!,
                sessionId: extra['sessionId']!,
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '/quiz/intro',
        builder: (context, state) => const QuizIntroScreen(),
        routes: [
          GoRoute(
            path: 'start',
            builder: (context, state) => const QuizScreen(),
          ),
          GoRoute(
            path: 'result',
            builder: (context, state) => const QuizResultScreen(),
          ),
          GoRoute(
            path: 'history',
            builder: (context, state) => const QuizHistoryScreen(),
          ),
          GoRoute(
            path: 'compare',
            builder: (context, state) {
              final results = state.extra as List<QuizResult>;
              return QuizComparisonScreen(results: results);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationScreen(),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/resume-analyzer',
        builder: (context, state) => const ResumeAnalyzerScreen(),
      ),
      GoRoute(
        path: '/sop-assistant',
        builder: (context, state) => const SopAssistantScreen(),
      ),
      GoRoute(
        path: '/interview-prep',
        builder: (context, state) => const InterviewPrepScreen(),
      ),
      GoRoute(
        path: '/shortlist-generator',
        builder: (context, state) => const ShortlistGeneratorScreen(),
      ),
      GoRoute(
        path: '/career-insight',
        builder: (context, state) {
          final track = state.extra as CareerTrack;
          return CareerInsightScreen(track: track);
        },
      ),
      GoRoute(
        path: '/scholarship-scout',
        builder: (context, state) => const ScholarshipScreen(),
      ),
      GoRoute(
        path: '/smart-notes',
        builder: (context, state) => const SmartNotesScreen(),
      ),
      GoRoute(
        path: '/mood-mirror',
        builder: (context, state) => const MoodMirrorScreen(),
      ),
      GoRoute(
        path: '/resource-vault',
        builder: (context, state) => const ResourceVaultScreen(),
      ),

      GoRoute(
        path: '/privacy',
        builder: (context, state) => const PrivacyControlsScreen(),
      ),
    ],
  );
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final dynamic _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
