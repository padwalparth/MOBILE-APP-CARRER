import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/repositories/recommendation_repository.dart';
import '../sources/quiz_data_source.dart';
import '../../../../core/services/open_router_service.dart';

class RecommendationRepositoryImpl implements RecommendationRepository {
  final FirebaseFirestore _firestore;
  final QuizDataSource _dataSource;
  final OpenRouterService _aiService = OpenRouterService();

  RecommendationRepositoryImpl(this._firestore, this._dataSource);

  @override
  Future<List<QuizQuestion>> getQuizQuestions() {
    return _dataSource.getQuestions();
  }

  @override
  Future<void> saveQuizResult(QuizResult result) async {
    try {
      if (result.userId != 'guest') {
        await _firestore.collection('quiz_results').add({
          'userId': result.userId,
          'scores': result.scores,
          'timestamp': Timestamp.fromDate(result.timestamp),
          'recommendedCareers': result.recommendedCareers,
        });
      }
    } catch (e) {
      // Ignore permission denied errors if user isn't fully authenticated
      print('Warning: Failed to save quiz result to Firestore: $e');
    }
  }

  @override
  Future<List<String>> getRecommendations(QuizResult result) async {
    try {
      final prompt = '''
Based on the following RIASEC personality scores, recommend exactly 3 specific career paths tailored for this student:
Realistic: ${result.scores['RIASEC_R'] ?? 0}
Investigative: ${result.scores['RIASEC_I'] ?? 0}
Artistic: ${result.scores['RIASEC_A'] ?? 0}
Social: ${result.scores['RIASEC_S'] ?? 0}
Enterprising: ${result.scores['RIASEC_E'] ?? 0}
Conventional: ${result.scores['RIASEC_C'] ?? 0}

Return ONLY the 3 career names, separated by commas, with no other text, numbering, or explanation.
''';

      final aiResponse = await _aiService.getChatCompletion([
        {'role': 'system', 'content': 'You are a precise career counselor AI.'},
        {'role': 'user', 'content': prompt},
      ]);
      
      final careers = aiResponse.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      if (careers.length >= 3) return careers.sublist(0, 3);
      if (careers.isNotEmpty) return careers;
      
    } catch (e) {
      print('AI Recommendation failed: $e');
    }
    
    // Fallback if AI fails or times out
    return ['Software Developer', 'Data Analyst', 'Product Manager'];
  }
}
