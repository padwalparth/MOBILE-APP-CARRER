import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/counselor_request.dart';

/// Fetches all users from Supabase with the role 'counselor'
final allCounselorsProvider = FutureProvider<List<UserEntity>>((ref) async {
  final supabase = Supabase.instance.client;
  
  final response = await supabase
      .from('users')
      .select()
      .eq('role', 'counselor')
      .order('rating', ascending: false);

  final List<dynamic> data = response as List<dynamic>;
  return data.map((row) => UserModel.fromSupabase(row as Map<String, dynamic>)).toList();
});

/// Fetches requests for the current counselor
final counselorRequestsProvider = FutureProvider<List<CounselorRequest>>((ref) async {
  final supabase = Supabase.instance.client;
  final authState = ref.watch(authStateChangesProvider);
  final user = authState.value;
  if (user == null) return [];

  final response = await supabase
      .from('counselor_requests')
      .select()
      .eq('counselor_id', user.id)
      .order('created_at', ascending: false);

  final List<dynamic> data = response as List<dynamic>;
  return data.map((row) => CounselorRequest.fromSupabase(row as Map<String, dynamic>)).toList();
});

/// REALTIME: Fetches requests for the current counselor as a stream
final counselorRequestsStreamProvider = StreamProvider<List<CounselorRequest>>((ref) {
  final supabase = Supabase.instance.client;
  final authState = ref.watch(authStateChangesProvider);
  final user = authState.value;
  if (user == null) return Stream.value([]);

  return supabase
      .from('counselor_requests')
      .stream(primaryKey: ['id'])
      .eq('counselor_id', user.id)
      .order('created_at')
      .map((data) => data.map((row) => CounselorRequest.fromSupabase(row)).toList());
});

/// REALTIME: Fetches requests for a specific student as a stream
final userCounselorRequestsStreamProvider = StreamProvider.family<List<CounselorRequest>, String>((ref, userId) {
  final supabase = Supabase.instance.client;
  
  return supabase
      .from('counselor_requests')
      .stream(primaryKey: ['id'])
      .eq('user_id', userId)
      .order('created_at')
      .map((data) => data.map((row) => CounselorRequest.fromSupabase(row)).toList());
});

/// Fetches requests for a specific student
final userCounselorRequestsProvider = FutureProvider.family<List<CounselorRequest>, String>((ref, userId) async {
  final supabase = Supabase.instance.client;
  
  final response = await supabase
      .from('counselor_requests')
      .select()
      .eq('user_id', userId)
      .order('created_at', ascending: false);

  final List<dynamic> data = response as List<dynamic>;
  return data.map((row) => CounselorRequest.fromSupabase(row as Map<String, dynamic>)).toList();
});

/// Handles booking operations for counselors
class CounselorActionsNotifier extends StateNotifier<AsyncValue<void>> {
  final SupabaseClient _supabase;
  final Ref _ref;

  CounselorActionsNotifier(this._supabase, this._ref) : super(const AsyncData(null));

  Future<void> bookCounselor({
    required String userId,
    required String userName,
    required String userEmail,
    required String counselorId,
    required String counselorName,
    Map<String, dynamic>? userContext,
  }) async {
    state = const AsyncLoading();
    try {
      await _supabase.from('counselor_requests').insert({
        'user_id': userId,
        'user_name': userName,
        'user_email': userEmail,
        'counselor_id': counselorId,
        'counselor_name': counselorName,
        'status': 'pending',
        'user_context': userContext,
      });
      state = const AsyncData(null);
      _ref.invalidate(allCounselorsProvider);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> updateRequestStatus(String requestId, String status) async {
    try {
      await _supabase
          .from('counselor_requests')
          .update({'status': status})
          .eq('id', requestId);
      _ref.invalidate(counselorRequestsProvider);
      _ref.invalidate(userCounselorRequestsProvider);
    } catch (e) {
      print('Error updating status: $e');
    }
  }

  Future<void> scheduleSession(String requestId, String scheduledTime) async {
    try {
      await _supabase
          .from('counselor_requests')
          .update({
            'status': 'approved',
            'scheduled_time': scheduledTime,
          })
          .eq('id', requestId);
      _ref.invalidate(counselorRequestsProvider);
      _ref.invalidate(userCounselorRequestsProvider);
    } catch (e) {
      print('Error scheduling session: $e');
    }
  }

}

final counselorActionProvider =
    StateNotifierProvider<CounselorActionsNotifier, AsyncValue<void>>((ref) {
  return CounselorActionsNotifier(Supabase.instance.client, ref);
});
