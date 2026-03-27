import 'package:equatable/equatable.dart';

class QuizResult extends Equatable {
  final String userId;
  final Map<String, int> scores; // {'RIASEC_R': 10, 'Skill_Coding': 5}
  final DateTime timestamp;
  final List<String> recommendedCareers; // List of career IDs or names

  const QuizResult({
    required this.userId,
    required this.scores,
    required this.timestamp,
    required this.recommendedCareers,
  });

  @override
  List<Object?> get props => [userId, scores, timestamp, recommendedCareers];
}
