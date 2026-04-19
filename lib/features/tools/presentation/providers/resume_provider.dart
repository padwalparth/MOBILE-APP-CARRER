import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/open_router_service.dart';
import '../../domain/entities/inline_suggestion.dart';
import '../../data/repositories/tools_firestore_repository.dart';
import '../../data/repositories/tools_repository_provider.dart';

class ResumeAnalysisResult {
  final int score;
  final List<String> missingKeywords;
  final List<InlineSuggestion> inlineSuggestions;
  final String overallFeedback;
  final bool isMismatch;

  const ResumeAnalysisResult({
    required this.score,
    required this.missingKeywords,
    required this.inlineSuggestions,
    required this.overallFeedback,
    this.isMismatch = false,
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
  final OpenRouterService _aiService;
  final ToolsFirestoreRepository _repo;

  ResumeNotifier(this._aiService, this._repo) : super(const ResumeState());

  Future<void> analyzeResume(String resumeText, String targetCareer) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final prompt = """
You are an expert ATS (Applicant Tracking System) and Career Coach. 
Analyze the provided resume against the target career of "$targetCareer".

Output MUST be strictly JSON mapping to this structure:
{
  "score": <0-100 integer representing how well the resume matches the career>,
  "missingKeywords": <array of strings, e.g. "Python", "Agile">,
  "overallFeedback": <a 2-3 sentence summary of what is good and what needs work>,
  "inlineSuggestions": [
    {
      "original_text": <exact substring from the resume that needs improvement>,
      "suggested_text": <the improved rewrite taking into account action verbs, metrics, etc.>,
      "reason": <short explanation of why this change is better>
    }
  ]
}

Provide up to 5 highly actionable inline suggestions. The `original_text` MUST exactly match a substring in the provided resume.

RESUME CONTENT:
$resumeText
""";

      final messages = [
        {'role': 'system', 'content': 'You are a strict JSON-only API. Only output valid JSON.'},
        {'role': 'user', 'content': prompt},
      ];

      // Try AI Analysis with 5s Timeout
      final Map<String, dynamic> responseJson = await _aiService
          .getJsonCompletion(messages)
          .timeout(const Duration(seconds: 5));

      final List<dynamic> rawSuggestions = responseJson['inlineSuggestions'] ?? [];
      final List<InlineSuggestion> inlineSuggestions = rawSuggestions
          .map((e) => InlineSuggestion.fromJson(e as Map<String, dynamic>))
          .toList();

      final result = ResumeAnalysisResult(
        score: responseJson['score'] ?? 0,
        missingKeywords: List<String>.from(responseJson['missingKeywords'] ?? []),
        inlineSuggestions: inlineSuggestions,
        overallFeedback: responseJson['overallFeedback'] ?? 'Analysis complete.',
      );

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await _repo.saveVersion(user.uid, 'resume', resumeText, score: result.score);
      }

      state = state.copyWith(isLoading: false, result: result);
    } catch (e) {
      // DYNAMIC RULE-BASED FALLBACK
      final fallbackResult = _performKeywordAnalysis(resumeText, targetCareer);
      state = state.copyWith(isLoading: false, result: fallbackResult);
    }
  }

  ResumeAnalysisResult _performKeywordAnalysis(String resume, String target) {
    final resumeLower = resume.toLowerCase();
    final targetLower = target.toLowerCase();

    // Industry Keyword Banks
    final industries = {
      'tech': ['software', 'developer', 'code', 'java', 'python', 'react', 'flutter', 'cloud', 'aws', 'api', 'backend', 'frontend', 'javascript', 'coding', 'web dev', 'mobile app'],
      'civil': ['civil', 'construction', 'site', 'autocad', 'structural', 'concrete', 'building', 'architecture', 'surveying', 'estimation', 'safety', 'project management', 'infrastructure'],
      'medical': ['medical', 'patient', 'diagnosis', 'hospital', 'clinic', 'surgical', 'nursing', 'pharma', 'biology', 'doctor', 'healthcare', 'treatment', 'clinical'],
      'finance': ['finance', 'accounts', 'audit', 'tax', 'banking', 'investment', 'ledger', 'excel', 'economy', 'budget', 'portfolio', 'cfa', 'ca'],
      'design': ['design', 'ui', 'ux', 'figma', 'creative', 'graphic', 'art', 'adobe', 'illustration', 'motion', 'video'],
    };

    // Detect Target Industry (Using most matches instead of first match)
    String targetIndustry = 'other';
    int maxTargetMatches = 0;
    for (final entry in industries.entries) {
      int matches = entry.value.where((k) => targetLower.contains(k)).length;
      if (matches > maxTargetMatches) {
        maxTargetMatches = matches;
        targetIndustry = entry.key;
      }
    }

    // Detect Resume Industry
    String resumeIndustry = 'other';
    int maxResumeMatches = 0;
    for (final entry in industries.entries) {
      int matches = entry.value.where((k) => resumeLower.contains(k)).length;
      if (matches > maxResumeMatches) {
        maxResumeMatches = matches;
        resumeIndustry = entry.key;
      }
    }

    // Determine if Mismatch
    bool isMismatch = targetIndustry != 'other' && resumeIndustry != 'other' && targetIndustry != resumeIndustry;

    // Calculate Dynamic Score
    int baseScore = isMismatch ? 12 : 35;
    int matchesScore = (maxResumeMatches * 8).clamp(0, 45); 
    int finalScore = (baseScore + matchesScore).clamp(5, 95);

    // Dynamic Feedback
    String feedback = isMismatch
        ? "🚨 **Career Mismatch Detected**: Your resume appears to be from the **${resumeIndustry.toUpperCase()}** industry, but you are applying for a **${targetIndustry.toUpperCase()}** role. We strongly recommend tailoring your experience to match $target."
        : "Your resume has some relevant keywords for $target, but lacks quantifiable metrics. For a higher score, include specific achievements like 'Increased efficiency by 20%'. AI analysis is temporarily slow, so this is a rule-based assessment.";

    List<String> missing = [];
    if (targetIndustry != 'other') {
      missing = industries[targetIndustry]!.where((k) => !resumeLower.contains(k)).take(5).toList();
    }

    return ResumeAnalysisResult(
      score: finalScore,
      missingKeywords: missing.isNotEmpty ? missing : ['Action Verbs', 'Quantifiable Metrics'],
      inlineSuggestions: [
        InlineSuggestion(
          originalText: resume.length > 40 ? resume.substring(0, 40) : resume,
          suggestedText: isMismatch ? 'Switch to a more relevant career track or rebuild your resume from scratch.' : 'Add measurable results to your profile.',
          reason: isMismatch ? 'Industry mismatch makes it extremely hard to pass ATS.' : 'Data-driven resumes are twice as likely to get interviewed.',
        ),
      ],
      overallFeedback: feedback,
      isMismatch: isMismatch,
    );
  }

  void removeSuggestion(InlineSuggestion suggestion) {
    if (state.result != null) {
      final updatedSuggestions = List<InlineSuggestion>.from(state.result!.inlineSuggestions)
        ..remove(suggestion);
      
      final updatedResult = ResumeAnalysisResult(
        score: state.result!.score,
        missingKeywords: state.result!.missingKeywords,
        inlineSuggestions: updatedSuggestions,
        overallFeedback: state.result!.overallFeedback,
        isMismatch: state.result!.isMismatch,
      );
      state = state.copyWith(result: updatedResult);
    }
  }

  void reset() {
    state = const ResumeState();
  }
}

final resumeProvider = StateNotifierProvider<ResumeNotifier, ResumeState>((ref) {
  final repo = ref.watch(toolsFirestoreRepositoryProvider);
  return ResumeNotifier(OpenRouterService(), repo);
});
