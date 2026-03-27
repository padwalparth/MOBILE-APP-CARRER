import 'package:flutter_riverpod/flutter_riverpod.dart';

class ResumeAnalysisResult {
  final int score;
  final List<String> missingKeywords;
  final List<String> suggestions;
  final String overallFeedback;

  const ResumeAnalysisResult({
    required this.score,
    required this.missingKeywords,
    required this.suggestions,
    required this.overallFeedback,
  });
}

class ResumeState {
  final bool isLoading;
  final ResumeAnalysisResult? result;
  final String? error;

  const ResumeState({
    this.isLoading = false,
    this.result,
    this.error,
  });

  ResumeState copyWith({
    bool? isLoading,
    ResumeAnalysisResult? result,
    String? error,
  }) {
    return ResumeState(
      isLoading: isLoading ?? this.isLoading,
      result: result ?? this.result,
      error: error ?? this.error,
    );
  }
}

class ResumeNotifier extends StateNotifier<ResumeState> {
  ResumeNotifier() : super(const ResumeState());

  Future<void> analyzeResume(String resumeText, String targetCareer) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Simulate AI Processing Delay
      await Future.delayed(const Duration(seconds: 2));

      // Mock AI Logic based on keywords
      final lowerResume = resumeText.toLowerCase();
      final List<String> keywords;
      
      if (targetCareer.toLowerCase().contains('software')) {
        keywords = ['python', 'git', 'data structures', 'algorithms', 'javascript'];
      } else if (targetCareer.toLowerCase().contains('doctor')) {
        keywords = ['biology', 'clinical', 'patient', 'medical', 'anatomy'];
      } else {
        keywords = ['leadership', 'communication', 'teamwork', 'projects'];
      }

      final foundKeywords = keywords.where((k) => lowerResume.contains(k)).toList();
      final missingKeywords = keywords.where((k) => !lowerResume.contains(k)).toList();
      
      final score = ((foundKeywords.length / keywords.length) * 100).toInt();

      final result = ResumeAnalysisResult(
        score: score,
        missingKeywords: missingKeywords,
        suggestions: [
          'Quantify your achievements with numbers (e.g., "Improved efficiency by 20%").',
          'Ensure your contact information is up to date.',
          if (missingKeywords.isNotEmpty) 'Try to incorporate missing keywords like: ${missingKeywords.take(2).join(", ")}.',
        ],
        overallFeedback: score > 70 
          ? 'Great job! Your resume aligns well with $targetCareer roles.' 
          : 'Your resume needs more optimization for $targetCareer. Focus on the missing skills.',
      );

      state = state.copyWith(isLoading: false, result: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Analysis failed. Please try again.');
    }
  }

  void reset() {
    state = const ResumeState();
  }
}

final resumeProvider = StateNotifierProvider<ResumeNotifier, ResumeState>((ref) {
  return ResumeNotifier();
});
