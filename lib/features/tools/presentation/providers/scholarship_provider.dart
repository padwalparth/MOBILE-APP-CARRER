import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/open_router_service.dart';

class ScholarshipState {
  final int step;
  final bool isLoading;
  final List<String> matches;
  final String? error;
  
  // Profile Data
  final String state;
  final String board;
  final String grade;
  final String category;
  final String income;
  final String interests;
  final String achievements;

  const ScholarshipState({
    this.step = 0,
    this.isLoading = false,
    this.matches = const [],
    this.error,
    this.state = '',
    this.board = '',
    this.grade = '',
    this.category = '',
    this.income = '',
    this.interests = '',
    this.achievements = '',
  });

  ScholarshipState copyWith({
    int? step,
    bool? isLoading,
    List<String>? matches,
    String? error,
    String? state,
    String? board,
    String? grade,
    String? category,
    String? income,
    String? interests,
    String? achievements,
  }) {
    return ScholarshipState(
      step: step ?? this.step,
      isLoading: isLoading ?? this.isLoading,
      matches: matches ?? this.matches,
      error: error, // Clear error if null is not passed explicitly but usually we want to clear it on new action
      state: state ?? this.state,
      board: board ?? this.board,
      grade: grade ?? this.grade,
      category: category ?? this.category,
      income: income ?? this.income,
      interests: interests ?? this.interests,
      achievements: achievements ?? this.achievements,
    );
  }
}

class ScholarshipNotifier extends StateNotifier<ScholarshipState> {
  final OpenRouterService _aiService;

  ScholarshipNotifier(this._aiService) : super(const ScholarshipState());

  void updateProfileField(String key, String value) {
    switch (key) {
      case 'state':
        state = state.copyWith(state: value);
        break;
      case 'board':
        state = state.copyWith(board: value);
        break;
      case 'grade':
        state = state.copyWith(grade: value);
        break;
      case 'category':
        state = state.copyWith(category: value);
        break;
      case 'income':
        state = state.copyWith(income: value);
        break;
      case 'interests':
        state = state.copyWith(interests: value);
        break;
      case 'achievements':
        state = state.copyWith(achievements: value);
        break;
    }
  }

  void nextStep(int totalSteps) {
    if (state.step < totalSteps - 1) {
      state = state.copyWith(step: state.step + 1);
    } else {
      _findScholarships();
    }
  }

  void previousStep() {
    if (state.step > 0) {
      state = state.copyWith(step: state.step - 1);
    }
  }

  void reset() {
    state = const ScholarshipState();
  }

  Future<void> _findScholarships() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // 1. Load local JSON data
      final String jsonString = await rootBundle.loadString('assets/data/scholarships.json');
      final List<dynamic> allScholarships = jsonDecode(jsonString);

      // 2. Local filtering (basic criteria)
      final incomeVal = int.tryParse(state.income) ?? 9999999;
      
      final filtered = allScholarships.where((s) {
        final List<dynamic> states = s['states'];
        final List<dynamic> boards = s['board'];
        final List<dynamic> grades = s['grades'];
        
        final stateMatch = states.contains('All') || states.contains(state.state);
        final boardMatch = boards.contains('All') || boards.contains(state.board);
        final gradeMatch = grades.contains('All') || grades.contains(state.grade);
        final categoryMatch = s['category'] == 'All' || s['category'] == state.category;
        final incomeMatch = incomeVal <= (s['income_limit'] as int);

        return stateMatch && boardMatch && gradeMatch && categoryMatch && incomeMatch;
      }).toList();

      // 3. Send to AI for final ranking and formatting
      final prompt = '''
You are ScholarshipScout, an accurate scholarship advisor for Indian students.
Only recommend real, safe, working scholarships. Use ONLY the provided list to recommend.

Scholarship Data:
${jsonEncode(filtered)}

Student Profile:
- State: ${state.state}
- Board: ${state.board}
- Grade: ${state.grade}
- Category: ${state.category}
- Family Income: ₹${state.income}
- Interests: ${state.interests}
- Achievements: ${state.achievements}

Respond with max 5 matches in this EXACT format (separated by double newlines):
**Scholarship Name**
Why it's a good match for this student.
🔗 [Apply here](link)
''';

      final aiResponse = await _aiService.getChatCompletion([
        {'role': 'system', 'content': 'You are ScholarshipScout, an AI expert for verified Indian scholarships.'},
        {'role': 'user', 'content': prompt}
      ]);

      // Split by double newline to get individual cards
      final chunks = aiResponse.split(RegExp(r'\n\n+')).where((s) => s.trim().isNotEmpty).toList();

      state = state.copyWith(
        isLoading: false,
        matches: chunks.isNotEmpty ? chunks : ['No specific matches found. Try broadening your criteria.'],
      );

    } catch (e) {
      // Fallback if AI fails: just format the locally filtered ones
      try {
        final String jsonString = await rootBundle.loadString('assets/data/scholarships.json');
        final List<dynamic> allScholarships = jsonDecode(jsonString);
        final incomeVal = int.tryParse(state.income) ?? 9999999;
        
        final filtered = allScholarships.where((s) {
          final List<dynamic> states = s['states'];
          final stateMatch = states.contains('All') || states.contains(state.state);
          final categoryMatch = s['category'] == 'All' || s['category'] == state.category;
          final incomeMatch = incomeVal <= (s['income_limit'] as int);
          return stateMatch && categoryMatch && incomeMatch;
        }).take(5).toList();

        final fallbackMatches = filtered.map((s) => 
          '**${s['name']}**\nDeadline: **${s['deadline']}**\n🔗 [Apply here](${s['url']})'
        ).toList();

        state = state.copyWith(
          isLoading: false,
          matches: fallbackMatches.isNotEmpty ? fallbackMatches : ['No matches found.'],
          error: 'AI matching failed, showing basic results.',
        );
      } catch (innerE) {
        // Absolute final fallback if even local file fails
        final absoluteFallbacks = [
          '**National Means Cum Merit Scholarship**\nFor Class 9-12 students with family income < ₹3.5L.\n🔗 [Apply on NSP](https://scholarships.gov.in)',
          '**HDFC Badhte Kadam Scholarship**\nFor students from Class 11 to PG courses.\n🔗 [Search on Buddy4Study](https://www.buddy4study.com)',
        ];
        state = state.copyWith(
          isLoading: false, 
          matches: absoluteFallbacks,
          error: 'System error: Providing general high-impact scholarships.'
        );
      }
    }
  }
}

final scholarshipProvider = StateNotifierProvider<ScholarshipNotifier, ScholarshipState>((ref) {
  final aiService = OpenRouterService();
  return ScholarshipNotifier(aiService);
});
