import 'package:flutter_test/flutter_test.dart';
import 'package:ai_career_guide/features/recommendation/logic/rule_based_engine.dart';
import 'package:ai_career_guide/features/recommendation/domain/entities/quiz_result.dart';

void main() {
  group('RuleBasedEngine Tests', () {
    test('Should return Engineering for RIASEC_R', () {
      final result = QuizResult(
        userId: 'test',
        scores: const {'RIASEC_R': 10},
        timestamp: DateTime.now(),
        recommendedCareers: const [],
      );
      final careers = RuleBasedEngine.getRecommendations(result);
      expect(careers, contains('Mechanical Engineer'));
    });

    test('Should return Medical for RIASEC_I', () {
      final result = QuizResult(
        userId: 'test',
        scores: const {'RIASEC_I': 10},
        timestamp: DateTime.now(),
        recommendedCareers: const [],
      );
      final careers = RuleBasedEngine.getRecommendations(result);
      expect(careers, contains('Doctor'));
    });

    test('Should return Designers for RIASEC_A', () {
      final result = QuizResult(
        userId: 'test',
        scores: const {'RIASEC_A': 10},
        timestamp: DateTime.now(),
        recommendedCareers: const [],
      );
      final careers = RuleBasedEngine.getRecommendations(result);
      expect(careers, contains('Graphic Designer'));
    });
  });
}
