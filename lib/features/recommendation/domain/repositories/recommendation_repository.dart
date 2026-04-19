import '../../domain/entities/quiz_question.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/entities/career_recommendation.dart';

abstract class RecommendationRepository {
  Future<List<QuizQuestion>> getQuizQuestions({String? stream, String? interest});
  Future<void> saveQuizResult(QuizResult result);
  Future<List<CareerRecommendation>> getRecommendations(QuizResult result);
  Future<List<QuizResult>> getQuizResults(String userId);
}
