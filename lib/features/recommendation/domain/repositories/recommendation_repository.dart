import '../../domain/entities/quiz_question.dart';
import '../../domain/entities/quiz_result.dart';

abstract class RecommendationRepository {
  Future<List<QuizQuestion>> getQuizQuestions();
  Future<void> saveQuizResult(QuizResult result);
  Future<List<String>> getRecommendations(QuizResult result);
}
