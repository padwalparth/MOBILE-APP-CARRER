import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

import '../../features/directory/presentation/screens/directory_screen.dart';
import '../../features/onboarding/presentation/screens/index_one_screen.dart';
import '../../features/onboarding/presentation/screens/basic_info_screen.dart';
import '../../features/main_app/presentation/screens/main_wrapper_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/edit_profile_screen.dart';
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
import '../../features/recommendation/presentation/screens/quiz_intro_screen.dart';
import '../../features/recommendation/presentation/screens/quiz_screen.dart';
import '../../features/recommendation/presentation/screens/quiz_result_screen.dart';
import '../../features/directory/presentation/screens/college_detail_screen.dart';
import '../../features/directory/domain/entities/college_entity.dart';
import '../../features/exams/presentation/screens/exam_detail_screen.dart';
import '../../features/exams/domain/entities/exam_entity.dart';
import '../../features/home/presentation/screens/notification_screen.dart';
import '../../features/tools/presentation/screens/resume_analyzer_screen.dart';
import '../../features/tools/presentation/screens/scholarship_screen.dart';
import '../../features/tools/presentation/screens/smart_notes_screen.dart';
import '../../features/tools/presentation/screens/mood_mirror_screen.dart';
import '../../features/tools/presentation/screens/resource_vault_screen.dart';
import '../../features/tools/presentation/screens/voice_feedback_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Watch the stream so we can pass it to refreshListenable
  // This ensures the router listens to auth changes
  final authStream = ref.watch(authStateChangesProvider.stream);
  
  return GoRouter(
    initialLocation: '/',
    refreshListenable: GoRouterRefreshStream(authStream),
    redirect: (context, state) {
      final authState = ref.read(authStateChangesProvider);
      final isLoggedIn = authState.value != null;
      
      final isLogin = state.uri.path == '/login';
      final isRegister = state.uri.path == '/register';
      final isSplash = state.uri.path == '/';

      if (authState.isLoading) return null;

      // If not logged in...
      if (!isLoggedIn) {
        // Allow access to public routes
        final isIndexOne = state.uri.path == '/index-one';
        if (isSplash || isIndexOne || isLogin || isRegister) {
          return null;
        }
        // Redirect everything else to Landing
        return '/index-one';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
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
        path: '/basic-info',
        builder: (context, state) => const BasicInfoScreen(),
      ),
      
      // Main App Shell (Bottom Navigation)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainWrapperScreen(navigationShell: navigationShell);
        },
        branches: [
          // Home Branch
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
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Roadmap Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/roadmap',
                builder: (context, state) => const RoadmapScreen(),
              ),
            ],
          ),
          // Bot Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bot',
                builder: (context, state) => const BotScreen(),
              ),
            ],
          ),
          // Settings/Profile Branch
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
      // Exam Routes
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
        ],
      ),
      // Admin Routes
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
        ],
      ),

      // Recommendation Engine Routes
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
        ],
      ),
      
      // Notification Route
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationScreen(),
      ),
      
      // Edit Profile Route
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),

      // Resume Analyzer Tool
      GoRoute(
        path: '/resume-analyzer',
        builder: (context, state) => const ResumeAnalyzerScreen(),
      ),

      // SOP Assistant Tool
      GoRoute(
        path: '/sop-assistant',
        builder: (context, state) => const SopAssistantScreen(),
      ),
      
      // Career Insight Deep-Dive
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
        path: '/voice-feedback',
        builder: (context, state) => const VoiceFeedbackScreen(),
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
