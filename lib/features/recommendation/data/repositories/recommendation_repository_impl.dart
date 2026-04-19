import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/entities/career_recommendation.dart';
import '../../domain/repositories/recommendation_repository.dart';
import '../sources/quiz_data_source.dart';
import '../../../../core/services/open_router_service.dart';
import '../../../../core/services/interest_graph_service.dart';

class RecommendationRepositoryImpl implements RecommendationRepository {
  final FirebaseFirestore _firestore;
  final QuizDataSource _dataSource;
  final OpenRouterService _aiService = OpenRouterService();

  RecommendationRepositoryImpl(this._firestore, this._dataSource);

  @override
  Future<List<QuizQuestion>> getQuizQuestions({String? stream, String? interest}) async {
    try {
      final prompt = '''
Generate 10 multiple-choice career discovery questions specifically for a student.
Context:
- Current Stream: ${stream ?? 'Undecided'}
- Specific Interest: ${interest ?? 'General Exploration'}

Format:
- Scenario-based questions that test aptitude and interest.
- Exactly 5 options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree']
- Unique IDs for each question.
- Categorize each by topic (e.g., 'Aptitude_Logic', 'Interest_Design', etc.).

Return ONLY a valid JSON array of objects with keys "id", "text", "options" (list), and "category".
Example: [{"id": "q1", "text": "You enjoy solving logical puzzles...", "options": ["Strongly Disagree", "Disagree", "Neutral", "Agree", "Strongly Agree"], "category": "Logic"}]
''';

      final aiResponse = await _aiService.getChatCompletion([
        {'role': 'system', 'content': 'You are a career counseling AI specializing in psychometric test generation.'},
        {'role': 'user', 'content': prompt},
      ]);
      
      final cleanedResponse = aiResponse.replaceAll('```json', '').replaceAll('```', '').trim();
      
      // Attempt robust cleaning if simple replace fails
      try {
        final List<dynamic> decodedList;
        final firstBracket = cleanedResponse.indexOf('[');
        final lastBracket = cleanedResponse.lastIndexOf(']');
        
        if (firstBracket != -1 && lastBracket != -1) {
           final jsonPart = cleanedResponse.substring(firstBracket, lastBracket + 1);
           decodedList = jsonDecode(jsonPart);
        } else {
           decodedList = jsonDecode(cleanedResponse);
        }
        
        return decodedList.map((q) => QuizQuestion(
          id: q['id'] ?? DateTime.now().toString(),
          text: q['text'] ?? '',
          options: List<String>.from(q['options'] ?? []),
          category: q['category'] ?? 'General',
        )).toList();
      } catch (e) {
        rethrow;
      }
      
    } catch (e) {
      print('AI Question Generation failed: $e. Falling back to static questions.');
    }
    
    // Fallback to static RIASEC questions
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
          'recommendedCareers': result.recommendedCareers.map((c) => c.toMap()).toList(),
        });
      }
    } catch (e) {
      print('Warning: Failed to save quiz result to Firestore: $e');
    }
  }

  @override
  Future<List<CareerRecommendation>> getRecommendations(QuizResult result) async {
    try {
      // Map highest RIASEC scores to clusters for graph context
      final topInterests = result.scores.entries
          .where((e) => e.value > 15) // Threshold for strong interest
          .map<String>((e) => _riasecToCluster(e.key))
          .toList();
      
      final graphContext = InterestGraphService.getGraphContextPrompt(topInterests);

      final prompt = '''
Based on the following RIASEC personality scores, recommend exactly 3 specific career paths tailored for this student.

Realistic: ${result.scores['RIASEC_R'] ?? 0}
Investigative: ${result.scores['RIASEC_I'] ?? 0}
Artistic: ${result.scores['RIASEC_A'] ?? 0}
Social: ${result.scores['RIASEC_S'] ?? 0}
Enterprising: ${result.scores['RIASEC_E'] ?? 0}
Conventional: ${result.scores['RIASEC_C'] ?? 0}

$graphContext

For each recommendation, provide:
1. The career name.
2. A confidence score between 0.0 and 1.0.
3. A brief explanation titled "Why did I get this?".
4. "insights": A JSON array of the top 3 specific factors contributing to this result (e.g., ["Investigative: 9/10", "Analytical Thinking", "Math Aptitude"]).
5. "counterfactual": A single sentence starting with "If..." that explains what would change the ranking (e.g., "If your Social score were higher, HR Management would rank higher.").

Format your response as a JSON array of objects with keys "name", "confidenceScore", "explanation", "insights", and "counterfactual".
Return ONLY the JSON array.
''';

      final aiResponse = await _aiService.getChatCompletion([
        {'role': 'system', 'content': 'You are an advanced career counselor AI that provides structured data insights.'},
        {'role': 'user', 'content': prompt},
      ]);
      
      final cleanedResponse = aiResponse.replaceAll('```json', '').replaceAll('```', '').trim();
      
      // Robust partial JSON extraction
      final firstBracket = cleanedResponse.indexOf('[');
      final lastBracket = cleanedResponse.lastIndexOf(']');
      if (firstBracket != -1 && lastBracket != -1) {
        final jsonPart = cleanedResponse.substring(firstBracket, lastBracket + 1);
        final List<dynamic> decoded = jsonDecode(jsonPart);
        return decoded.map((item) => CareerRecommendation.fromMap(item)).toList();
      }
      
      throw const FormatException('Failed to extract JSON array from AI response');
      
    } catch (e) {
      print('AI Recommendation failed: $e');
    }
    
    // Fallback if AI fails or times out
    return const [
      CareerRecommendation(
        name: 'Software Developer', 
        confidenceScore: 0.85, 
        explanation: 'Based on your analytical profile, software engineering offers a great balance of logic and building.',
        insights: ['Math Aptitude: High', 'Analytical Thinking', 'Realistic: 8/10'],
        counterfactual: 'If your Artistic score were higher, UX Design would be a strong match.',
      ),
      CareerRecommendation(
        name: 'Data Scientist', 
        confidenceScore: 0.78, 
        explanation: 'Your investigative traits suggest a high aptitude for finding patterns in complex data.',
        insights: ['Investigative: 9/10', 'Logic & Research', 'Curiosity'],
        counterfactual: 'If your Enterprising score were higher, Business Analytics would rank #1.',
      ),
      CareerRecommendation(
        name: 'Product Manager', 
        confidenceScore: 0.72, 
        explanation: 'Your leadership and organizational interests align well with cross-functional product roles.',
        insights: ['Enterprising: 7/10', 'Org. Skills', 'Social Dynamics'],
        counterfactual: 'If your Conventional score were higher, Operations Management would be recommended.',
      ),
    ];
  }

  @override
  Future<List<QuizResult>> getQuizResults(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('quiz_results')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        final careers = (data['recommendedCareers'] as List? ?? [])
            .map((c) => CareerRecommendation.fromMap(c as Map<String, dynamic>))
            .toList();

        return QuizResult(
          userId: data['userId'] ?? '',
          scores: Map<String, int>.from(data['scores'] ?? {}),
          timestamp: (data['timestamp'] as Timestamp).toDate(),
          recommendedCareers: careers,
        );
      }).toList();
    } catch (e) {
      // Fallback for missing index or query failure: try without ordering
      try {
        final snapshot = await _firestore
            .collection('quiz_results')
            .where('userId', isEqualTo: userId)
            .get();
            
        final results = snapshot.docs.map((doc) {
          final data = doc.data();
          final careers = (data['recommendedCareers'] as List? ?? [])
              .map((c) => CareerRecommendation.fromMap(c as Map<String, dynamic>))
              .toList();

          return QuizResult(
            userId: data['userId'] ?? '',
            scores: Map<String, int>.from(data['scores'] ?? {}),
            timestamp: (data['timestamp'] as Timestamp).toDate(),
            recommendedCareers: careers,
          );
        }).toList();
        
        // Manual sort in memory if Firestore index isn't ready
        results.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        return results;
      } catch (innerE) {
        print('Error fetching quiz results: $innerE');
        return [];
      }
    }
  }

  String _riasecToCluster(String key) {
    switch (key.toUpperCase()) {
      case 'RIASEC_R': return 'Software Engineering'; 
      case 'RIASEC_I': return 'Data Science'; 
      case 'RIASEC_A': return 'Arts/Design'; 
      case 'RIASEC_S': return 'Medical/MBBS'; 
      case 'RIASEC_E': return 'Finance/Commerce'; 
      default: return 'Finance/Commerce'; 
    }
  }
}
