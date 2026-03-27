import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/repositories/recommendation_repository.dart';
import '../../data/repositories/recommendation_repository_impl.dart';
import '../../data/sources/quiz_data_source.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

// Dependency Injection
final recommendationRepositoryProvider = Provider<RecommendationRepository>((ref) {
  return RecommendationRepositoryImpl(FirebaseFirestore.instance, QuizDataSource());
});

// State
class QuizState {
  final bool isLoading;
  final List<QuizQuestion> questions;
  final int currentQuestionIndex;
  final Map<String, int> scores; // Category -> Score
  final QuizResult? result;

  const QuizState({
    this.isLoading = false,
    this.questions = const [],
    this.currentQuestionIndex = 0,
    this.scores = const {},
    this.result,
  });

  QuizState copyWith({
    bool? isLoading,
    List<QuizQuestion>? questions,
    int? currentQuestionIndex,
    Map<String, int>? scores,
    QuizResult? result,
  }) {
    return QuizState(
      isLoading: isLoading ?? this.isLoading,
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      scores: scores ?? this.scores,
      result: result ?? this.result,
    );
  }
}

// Controller
class QuizNotifier extends StateNotifier<QuizState> {
  final RecommendationRepository _repository;
  final String _userId;
  final Ref _ref;

  QuizNotifier(this._repository, this._userId, this._ref) : super(const QuizState());

  Future<void> loadQuestions() async {
    state = state.copyWith(isLoading: true);
    final questions = await _repository.getQuizQuestions();
    state = state.copyWith(isLoading: false, questions: questions);
  }

  void answerQuestion(String category, int score) {
    final currentScores = Map<String, int>.from(state.scores);
    currentScores[category] = (currentScores[category] ?? 0) + score;

    if (state.currentQuestionIndex < state.questions.length - 1) {
      state = state.copyWith(
        scores: currentScores,
        currentQuestionIndex: state.currentQuestionIndex + 1,
      );
    } else {
      _finishQuiz(currentScores);
    }
  }

  Future<void> _finishQuiz(Map<String, int> finalScores) async {
    state = state.copyWith(isLoading: true, scores: finalScores);
    
    // Create Result
    final result = QuizResult(
      userId: _userId,
      scores: finalScores,
      timestamp: DateTime.now(),
      recommendedCareers: [],
    );

    // Get Recommendations
    final recommendations = await _repository.getRecommendations(result);
    final finalResult = QuizResult(
      userId: _userId,
      scores: finalScores,
      timestamp: DateTime.now(),
      recommendedCareers: recommendations,
    );

    // Save to Firestore
    await _repository.saveQuizResult(finalResult);

    // PERSISTENCE CONNECTION: Update user's interest field if a top recommendation exists
    if (recommendations.isNotEmpty && _userId != 'guest') {
      final topInterest = recommendations.first;
      await _ref.read(authControllerProvider.notifier).updateInterest(topInterest);
    }

    state = state.copyWith(isLoading: false, result: finalResult);
  }
}

final quizProvider = StateNotifierProvider.autoDispose<QuizNotifier, QuizState>((ref) {
  final user = ref.watch(authStateChangesProvider).value;
  final repository = ref.watch(recommendationRepositoryProvider);
  return QuizNotifier(repository, user?.id ?? 'guest', ref);
});
