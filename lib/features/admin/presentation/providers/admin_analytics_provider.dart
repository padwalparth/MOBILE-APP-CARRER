import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_career_guide/features/admin/data/repositories/admin_repository.dart';
import 'package:ai_career_guide/features/auth/domain/entities/user_entity.dart';
import 'package:ai_career_guide/features/admin/data/models/review_model.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';
import 'package:ai_career_guide/core/utils/data_seeder.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository();
});

class AdminAnalyticsState {
  final bool isLoading;
  final Map<String, dynamic>? stats;
  final List<UserEntity> users;
  final List<UserEntity> students;
  final List<UserEntity> counselors;
  final List<Map<String, dynamic>> sessions;
  final List<ReviewModel> reviews;
  final List<Map<String, dynamic>> securityLogs;
  final String? error;

  AdminAnalyticsState({
    this.isLoading = false,
    this.stats,
    this.users = const [],
    this.students = const [],
    this.counselors = const [],
    this.sessions = const [],
    this.reviews = const [],
    this.securityLogs = const [],
    this.error,
  });

  AdminAnalyticsState copyWith({
    bool? isLoading,
    Map<String, dynamic>? stats,
    List<UserEntity>? users,
    List<UserEntity>? students,
    List<UserEntity>? counselors,
    List<Map<String, dynamic>>? sessions,
    List<ReviewModel>? reviews,
    List<Map<String, dynamic>>? securityLogs,
    String? error,
  }) {
    return AdminAnalyticsState(
      isLoading: isLoading ?? this.isLoading,
      stats: stats ?? this.stats,
      users: users ?? this.users,
      students: students ?? this.students,
      counselors: counselors ?? this.counselors,
      sessions: sessions ?? this.sessions,
      reviews: reviews ?? this.reviews,
      securityLogs: securityLogs ?? this.securityLogs,
      error: error ?? this.error,
    );
  }
}

class AdminAnalyticsNotifier extends StateNotifier<AdminAnalyticsState> {
  final AdminRepository _repo;
  final Ref _ref;

  AdminAnalyticsNotifier(this._repo, this._ref) : super(AdminAnalyticsState());

  Future<void> loadDashboardData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final authState = _ref.read(authStateChangesProvider);
      final user = authState.value;
      
      // Auto-ensure admin record for known admin emails
      if (user != null && (user.email == 'padwalparth7@gmail.com' || user.email == 'admin@careerguide.com' || user.role == 'admin')) {
        print('DEBUG: Admin session detected for ${user.email}. Ensuring profile...');
        await _repo.ensureAdminRecord(user.id, user.email);
      }

      final stats = await _repo.getGlobalStats();
      final users = await _repo.getAllUsers();
      final sessions = await _repo.getAllChatSessions();
      final reviews = await _repo.getReviews();
      final logs = await _repo.getSecurityLogs();

      final students = users.where((u) => u.role.toLowerCase().trim() == 'student').toList();
      final counselors = users.where((u) => u.role.toLowerCase().trim() == 'counselor').toList();

      print('DEBUG: Data loaded. Students: ${students.length}, Counselors: ${counselors.length}');

      state = state.copyWith(
        isLoading: false,
        stats: stats,
        users: users,
        students: students,
        counselors: counselors,
        sessions: sessions,
        reviews: reviews,
        securityLogs: logs,
      );
    } catch (e) {
      print('DEBUG: loadDashboardData failed: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> flagChat(String userId, String sessionId, bool isFlagged) async {
    try {
      await _repo.flagSession(userId, sessionId, isFlagged);
      final updatedSessions = state.sessions.map((s) {
        if (s['id'] == sessionId) return {...s, 'isFlagged': isFlagged};
        return s;
      }).toList();
      state = state.copyWith(sessions: updatedSessions);
    } catch (e) {
      state = state.copyWith(error: 'Failed to flag: $e');
    }
  }

  Future<void> addCounselorNote(String userId, String note) async {
    try {
      await _repo.saveCounselorNote(userId, note);
    } catch (e) {
      state = state.copyWith(error: 'Failed to save note: $e');
    }
  }

  Future<bool> addCounselor({
    required String name,
    required String email,
    required String password,
    required String specialization,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.addCounselorAccount(
        name: name,
        email: email,
        password: password,
        specialization: specialization,
      );
      await loadDashboardData();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to add counselor: $e');
      return false;
    }
  }

  Future<void> selfHeal() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      print('DEBUG: Self-heal starting...');

      final authState = _ref.read(authStateChangesProvider);
      final user = authState.value;

      if (user != null) {
        final email = user.email.toLowerCase();
        if (email == 'padwalparth7@gmail.com' || email == 'admin@careerguide.com' || user.role.toLowerCase().trim() == 'admin') {
           print('DEBUG: Validating Admin status for $email...');
           await _repo.ensureAdminRecord(user.id, user.email);
        }
      }

      print('DEBUG: Re-seeding database with master records...');
      final results = await DataSeeder.seedData();
      
      final failures = results.entries.where((e) => !e.value.success).toList();

      if (failures.isNotEmpty) {
        final errorMsg = failures.map((e) => '${e.key}: ${e.value.error}').join('\n');
        print('DEBUG: Seeding partial failures:\n$errorMsg');
        state = state.copyWith(error: errorMsg);
      }

      print('DEBUG: Post-seeding refresh...');
      await loadDashboardData();

      state = state.copyWith(isLoading: false);
      print('DEBUG: Self-heal successfully completed.');
    } catch (e) {
      print('DEBUG: Self-heal failed: $e');
      state = state.copyWith(isLoading: false, error: 'Self-heal failed: $e');
    }
  }

  Future<void> provisionAccount(String role) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final authState = _ref.read(authStateChangesProvider);
      final user = authState.value;
      
      if (user == null) throw Exception('No authenticated user found');

      await DataSeeder.provisionUser(user.id, user.email, role);
      await loadDashboardData();
      
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Provisioning failed: $e');
    }
  }
}

final adminAnalyticsProvider =
    StateNotifierProvider<AdminAnalyticsNotifier, AdminAnalyticsState>((ref) {
  return AdminAnalyticsNotifier(ref.watch(adminRepositoryProvider), ref);
});
