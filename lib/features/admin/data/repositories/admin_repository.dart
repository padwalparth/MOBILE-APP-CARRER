import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ai_career_guide/core/services/supabase_service.dart';
import 'package:ai_career_guide/features/auth/domain/entities/user_entity.dart';
import 'package:ai_career_guide/features/auth/data/models/user_model.dart';
import 'package:ai_career_guide/features/admin/data/models/review_model.dart';

class AdminRepository {
  SupabaseClient get _db => SupabaseService.client;

  // ─── Ensure Master Admin record exists in Supabase ───────────────────────
  Future<void> ensureAdminRecord(String uid, String email) async {
    try {
      await _db.from('users').upsert({
        'id': uid,
        'email': email,
        'name': 'Master Admin',
        'role': 'admin',
        'has_completed_onboarding': true,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'id');
    } catch (e) {
      print('DEBUG: AdminRepository.ensureAdminRecord error: $e');
      rethrow;
    }
  }

  // ─── Global Stats (Strictly Supabase) ─────────────────────────────────────
  Future<Map<String, dynamic>> getGlobalStats() async {
    final stats = <String, dynamic>{
      'totalUsers': 0,
      'totalStudents': 0,
      'totalCounselors': 0,
      'completedOnboarding': 0,
      'totalReviews': 0,
      'activeSessions': 0,
      'topCareers': [],
      'onboardingRate': 0.0,
    };

    try {
      print('DEBUG: AdminRepository fetching global stats...');

      // 1. Core Counts using compatible syntax
      try {
        final res = await _db.from('users').select('id, role');
        final usersList = (res as List);
        stats['totalUsers'] = usersList.length;
        stats['totalStudents'] = usersList.where((u) => (u['role']?.toString() ?? '').toLowerCase().trim() == 'student').length;
        stats['totalCounselors'] = usersList.where((u) => (u['role']?.toString() ?? '').toLowerCase().trim() == 'counselor').length;
        
        print('DEBUG: stats parsed -> total: ${stats['totalUsers']}, students: ${stats['totalStudents']}, counselors: ${stats['totalCounselors']}');
      } catch (e) { 
        print('Error fetching users breakdown: $e'); 
      }

      try {
        // Fetch students who have completed onboarding
        final res = await _db.from('users').select('id').eq('has_completed_onboarding', true);
        final completedOnboardingUsers = (res as List).length;
        // In this app, we specifically care about student onboarding rate for this stat
        stats['completedOnboarding'] = completedOnboardingUsers;
        print('DEBUG: users with completedOnboarding = ${stats['completedOnboarding']}');
      } catch (e) { print('Error fetching onboarding count: $e'); }

      try {
        final res = await _db.from('reviews').select('id');
        stats['totalReviews'] = (res as List).length;
        print('DEBUG: totalReviews = ${stats['totalReviews']}');
      } catch (e) { print('Error fetching reviews count: $e'); }

      try {
        final res = await _db.from('chat_sessions').select('id');
        stats['activeSessions'] = (res as List).length;
        print('DEBUG: activeSessions = ${stats['activeSessions']}');
      } catch (e) { print('Error fetching chats count: $e'); }

      // 2. Career Trends
      try {
        final quizRes = await _db.from('quiz_results').select('recommended_careers');
        final careerCounts = <String, int>{};
        for (var row in (quizRes as List)) {
          final careers = row['recommended_careers'];
          if (careers is List) {
            for (var career in careers) {
              final name = career is Map ? career['name']?.toString() : career?.toString();
              if (name != null) careerCounts[name] = (careerCounts[name] ?? 0) + 1;
            }
          }
        }
        final topCareers = careerCounts.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        stats['topCareers'] = topCareers.take(5).map((e) => {'name': e.key, 'count': e.value}).toList();
        print('DEBUG: processed topCareers: ${stats['topCareers'].length}');
      } catch (e) {
        print('DEBUG: Career trends failed: $e');
      }

      // Calculate rates
      final totalS = stats['totalStudents'] as int;
      final compO = stats['completedOnboarding'] as int;
      stats['onboardingRate'] = totalS > 0 ? (compO / totalS) * 100 : 0.0;
      print('DEBUG: stats fetch complete. Onboarding Rate: ${stats['onboardingRate']}');

      return stats;
    } catch (e) {
      print('DEBUG: AdminRepository.getGlobalStats fallback fatal error: $e');
      return stats;
    }
  }

  // ─── All Users ────────────────────────────────────────────────────────────
  Future<List<UserEntity>> getAllUsers() async {
    try {
      final res = await _db.from('users').select().order('updated_at', ascending: false);
      return (res as List).map((row) => UserModel.fromSupabase(row)).toList();
    } catch (e) {
      print('DEBUG: AdminRepository.getAllUsers error: $e');
      rethrow;
    }
  }

  // ─── Security Logs ────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getSecurityLogs() async {
    try {
      final res = await _db
          .from('security_logs')
          .select()
          .order('created_at', ascending: false)
          .limit(20);
      return (res as List).map((row) => {
        'id': row['id']?.toString() ?? '',
        'action': row['action'] ?? '',
        'details': row['details'] ?? '',
        'timestamp': DateTime.tryParse(row['created_at'] ?? '') ?? DateTime.now(),
      }).toList();
    } catch (e) {
      print('DEBUG: AdminRepository.getSecurityLogs error: $e');
      rethrow;
    }
  }

  // ─── Reviews ─────────────────────────────────────────────────────────────
  Future<List<ReviewModel>> getReviews() async {
    try {
      final res = await _db
          .from('reviews')
          .select()
          .order('created_at', ascending: false);
      return (res as List).map((row) => ReviewModel.fromSupabase(row)).toList();
    } catch (e) {
      print('DEBUG: AdminRepository.getReviews error: $e');
      rethrow;
    }
  }

  // ─── Chat Sessions ────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getAllChatSessions() async {
    try {
      final res = await _db
          .from('chat_sessions')
          .select()
          .order('last_active', ascending: false)
          .limit(50);
      return (res as List).map((row) => {
        'id': row['id']?.toString() ?? '',
        'userId': row['student_id']?.toString() ?? 'Unknown',
        'title': row['title'] ?? 'Chat',
        'lastActive': DateTime.tryParse(row['last_active'] ?? '') ?? DateTime.now(),
        'isFlagged': row['is_flagged'] ?? false,
        'messageCount': row['message_count'] ?? 0,
      }).toList();
    } catch (e) {
      print('DEBUG: AdminRepository.getAllChatSessions error: $e');
      rethrow;
    }
  }

  // ─── Flag Session ─────────────────────────────────────────────────────────
  Future<void> flagSession(String userId, String sessionId, bool isFlagged) async {
    await _db
        .from('chat_sessions')
        .update({'is_flagged': isFlagged})
        .eq('id', sessionId);
  }

  // ─── Counselor Notes ──────────────────────────────────────────────────────
  Future<void> saveCounselorNote(String userId, String note) async {
    await _db.from('counselor_notes').insert({
      'user_id': userId,
      'text': note,
      'author': 'Admin',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // ─── User Quiz Results ────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getUserQuizResults(String userId) async {
    final res = await _db
        .from('quiz_results')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (res as List).cast<Map<String, dynamic>>();
  }

  // ─── Add Counselor (Strictly Supabase) ────────────────────────────────────
  Future<void> addCounselorAccount({
    required String name,
    required String email,
    required String password,
    required String specialization,
  }) async {
    try {
      // FIX: Use a background client with a No-op storage to avoid logging out the admin
      // and prevent the "asyncStorage != null" assertion error on mobile/web.
      final bgClient = SupabaseClient(
        SupabaseService.url, 
        SupabaseService.anonKey,
        authOptions: AuthClientOptions(
          pkceAsyncStorage: _NoopAuthStorage(),
        ),
      );
      
      final res = await bgClient.auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );

      if (res.user != null) {
        // FIX: Use pgClient to perform the initial profile creation. 
        // This satisfies the "Users_Self_Access" policy because it's the new user 
        // who is technically performing the insert.
        await bgClient.from('users').upsert({
          'id': res.user!.id,
          'email': email,
          'name': name,
          'role': 'counselor',
          'specialization': specialization,
          'rating': 5.0,
          'review_count': 0,
          'experience': 2,
          'has_completed_onboarding': true,
        }, onConflict: 'id');
      }
    } catch (e) {
      print('DEBUG: AdminRepository.addCounselorAccount error: $e');
      rethrow;
    }
  }
}

/// A dummy storage implementation for background auth tasks
/// to satisfy the Supabase SDK's requirements without affecting main app session.
class _NoopAuthStorage extends GotrueAsyncStorage {
  @override
  Future<String?> getItem({required String key}) async => null;
  @override
  Future<void> removeItem({required String key}) async {}
  @override
  Future<void> setItem({required String key, required String value}) async {}
}
