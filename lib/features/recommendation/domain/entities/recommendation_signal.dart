import 'package:equatable/equatable.dart';

class RecommendationFeedback extends Equatable {
  final String userId;
  final String recommendationName;
  final bool isHelpful;
  final String? comments;
  final DateTime timestamp;

  const RecommendationFeedback({
    required this.userId,
    required this.recommendationName,
    required this.isHelpful,
    this.comments,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [userId, recommendationName, isHelpful, comments, timestamp];

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'recommendationName': recommendationName,
      'isHelpful': isHelpful,
      'comments': comments,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

class CareerOutcome extends Equatable {
  final String userId;
  final String careerName;
  final String status; // 'exploring', 'applied', 'enrolled', 'success'
  final DateTime updatedAt;

  const CareerOutcome({
    required this.userId,
    required this.careerName,
    required this.status,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [userId, careerName, status, updatedAt];

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'careerName': careerName,
      'status': status,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
