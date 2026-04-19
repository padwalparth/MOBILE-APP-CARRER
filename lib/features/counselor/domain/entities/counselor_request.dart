import 'package:equatable/equatable.dart';

class CounselorRequest extends Equatable {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String counselorId;
  final String counselorName;
  final DateTime timestamp;
  final String status; // 'pending', 'approved', 'declined', 'resolved'
  final String sessionId;
  final String scheduledTime;
  final Map<String, dynamic>? userContext;

  const CounselorRequest({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.counselorId,
    required this.counselorName,
    required this.timestamp,
    required this.status,
    required this.sessionId,
    this.scheduledTime = '',
    this.userContext,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        userEmail,
        counselorId,
        counselorName,
        timestamp,
        status,
        sessionId,
        scheduledTime,
        userContext,
      ];

  // ── Legacy Firestore factory ─────────────────────────────────────────────
  factory CounselorRequest.fromMap(Map<String, dynamic> map, String id) {
    return CounselorRequest(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userEmail: map['userEmail'] ?? '',
      counselorId: map['counselorId'] ?? '',
      counselorName: map['counselorName'] ?? '',
      timestamp: (map['timestamp'] as dynamic)?.toDate() ?? DateTime.now(),
      status: map['status'] ?? 'pending',
      sessionId: map['sessionId'] ?? '',
      scheduledTime: map['scheduledTime'] ?? '',
      userContext: map['userContext'],
    );
  }

  // ── Supabase factory ─────────────────────────────────────────────────────
  factory CounselorRequest.fromSupabase(Map<String, dynamic> row) {
    return CounselorRequest(
      id: row['id']?.toString() ?? '',
      userId: row['user_id']?.toString() ?? '',
      userName: row['user_name'] ?? '',
      userEmail: row['user_email'] ?? '',
      counselorId: row['counselor_id']?.toString() ?? '',
      counselorName: row['counselor_name'] ?? '',
      timestamp: DateTime.tryParse(row['created_at'] ?? '') ?? DateTime.now(),
      status: row['status'] ?? 'pending',
      sessionId: row['session_id']?.toString() ?? '',
      scheduledTime: row['scheduled_time'] ?? '',
      userContext: row['user_context'] is Map ? row['user_context'] : null,
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'user_id': userId,
      'user_name': userName,
      'user_email': userEmail,
      'counselor_id': counselorId,
      'counselor_name': counselorName,
      'status': status,
      'session_id': sessionId,
      'scheduled_time': scheduledTime,
      'user_context': userContext,
      'created_at': timestamp.toIso8601String(),
    };
  }
}

