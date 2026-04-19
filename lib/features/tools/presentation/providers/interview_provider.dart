import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/open_router_service.dart';

class InterviewQuestion {
  final String question;
  final String? guide;
  final String? userAnswer;
  final String? feedback;
  final int? score;

  const InterviewQuestion({
    required this.question,
    this.guide,
    this.userAnswer,
    this.feedback,
    this.score,
  });

  InterviewQuestion copyWith({
    String? userAnswer,
    String? feedback,
    int? score,
  }) {
    return InterviewQuestion(
      question: question,
      guide: guide,
      userAnswer: userAnswer ?? this.userAnswer,
      feedback: feedback ?? this.feedback,
      score: score ?? this.score,
    );
  }
}

class InterviewState {
  final bool isLoading;
  final String? targetRole;
  final List<InterviewQuestion> questions;
  final int currentQuestionIndex;
  final String? error;
  final bool isCompleted;

  const InterviewState({
    this.isLoading = false,
    this.targetRole,
    this.questions = const [],
    this.currentQuestionIndex = 0,
    this.error,
    this.isCompleted = false,
  });

  InterviewState copyWith({
    bool? isLoading,
    String? targetRole,
    List<InterviewQuestion>? questions,
    int? currentQuestionIndex,
    String? error,
    bool? isCompleted,
  }) {
    return InterviewState(
      isLoading: isLoading ?? this.isLoading,
      targetRole: targetRole ?? this.targetRole,
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      error: error ?? this.error,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class InterviewNotifier extends StateNotifier<InterviewState> {
  final OpenRouterService _aiService;

  InterviewNotifier(this._aiService) : super(const InterviewState());

  Future<void> startInterview(String role) async {
    state = state.copyWith(isLoading: true, targetRole: role, error: null);

    try {
      final prompt = """
Generate 10 interview questions for the role of "$role". 
For each question, provide a short "how_to_answer" guide (2 sentences) explaining what to focus on.

Output MUST be a strictly valid JSON object:
{
  "questions": [
    {
      "question": "What is...",
      "how_to_answer": "Focus on..."
    },
    ...
  ]
}
""";

      final messages = [
        {'role': 'system', 'content': 'You are a professional HR recruiter. Output only JSON.'},
        {'role': 'user', 'content': prompt},
      ];

      final response = await _aiService.getJsonCompletion(messages).timeout(const Duration(seconds: 5));
      final List<dynamic> qList = response['questions'] ?? [];
      
      state = state.copyWith(
        isLoading: false,
        questions: qList.map((q) => InterviewQuestion(
          question: q['question'].toString(),
          guide: q['how_to_answer'].toString(),
        )).toList(),
        currentQuestionIndex: 0,
        isCompleted: false,
      );
    } catch (e) {
      // Specialized fallback using frequency-counting detection
      final roleLower = role.toLowerCase();
      final industries = {
        'tech': ['software', 'developer', 'code', 'java', 'python', 'react', 'flutter', 'cloud', 'aws', 'api', 'backend', 'frontend', 'javascript', 'coding', 'web dev', 'mobile app'],
        'civil': ['civil', 'construction', 'site', 'autocad', 'structural', 'concrete', 'building', 'architecture', 'surveying', 'estimation', 'safety', 'project management', 'infrastructure'],
        'medical': ['medical', 'patient', 'diagnosis', 'hospital', 'clinic', 'surgical', 'nursing', 'pharma', 'biology', 'doctor', 'healthcare', 'treatment', 'clinical'],
      };

      String detectedInd = 'other';
      int maxM = 0;
      for(final e in industries.entries) {
        int m = e.value.where((k) => roleLower.contains(k)).length;
        if(m > maxM) { maxM = m; detectedInd = e.key; }
      }

      List<Map<String, String>> fallbackData = [];

      if (detectedInd == 'tech') {
        fallbackData = [
          {"q": "What is the difference between recursion and iteration?", "g": "Discuss stack space, time complexity, and base cases."},
          {"q": "Explain the concept of Big O notation.", "g": "Focus on worst-case performance and scalability."},
          {"q": "How do you handle memory leaks in code?", "g": "Discuss tools like Valgrind and concepts like RAII."},
          {"q": "What is Object-Oriented Programming?", "g": "Define Encapsulation, Inheritance, Polymorphism, and Abstraction."},
          {"q": "Explain REST API architectural style.", "g": "Discuss statelessness, methods (GET, POST), and JSON format."},
        ];
      } else if (detectedInd == 'civil') {
        fallbackData = [
          {"q": "How do you ensure structural integrity for high-rise buildings?", "g": "Discuss load calculations, material quality, and safety standards like AISC or Eurocodes."},
          {"q": "What is the importance of a soil survey before construction?", "g": "Explain bearing capacity, settlement risks, and foundation design selection."},
          {"q": "How do you handle project delays in construction?", "g": "Focus on resource relocation, client communication, and critical path analysis."},
          {"q": "Describe the process of concrete curing.", "g": "Discuss hydration, temperature control, and its impact on strength."},
          {"q": "What safety protocols are essential on a construction site?", "g": "Mention PPE, OSHA compliance, and regular site inspections."},
        ];
      } else if (detectedInd == 'medical') {
        fallbackData = [
          {"q": "How do you handle a disagreement about patient care?", "g": "Prioritize patient safety and open communication."},
          {"q": "Describe a time you delivered bad news.", "g": "Focus on empathy, clarity, and support."},
          {"q": "How do you stay updated with medical advancements?", "g": "Mention journals and continuous learning."},
          {"q": "Tell me about a high-pressure clinical situation.", "g": "Focus on calm checklists and coordination."},
          {"q": "How do you ensure patient confidentiality?", "g": "Discuss HIPAA and discretion."},
        ];
      } else {
        fallbackData = [
          {"q": "Tell me about yourself.", "g": "Use the Past-Present-Future model."},
          {"q": "What is your greatest weakness?", "g": "Mention a real skill gap and how you are fixing it."},
          {"q": "Why do you want to work for us?", "g": "Show alignment with company culture."},
          {"q": "Describe a difficult conflict.", "g": "Use the STAR method."},
          {"q": "What are your salary expectations?", "g": "Give a range based on research."},
        ];
      }
      
      state = state.copyWith(
        isLoading: false,
        questions: fallbackData.map((d) => InterviewQuestion(question: d['q']!, guide: d['g']!)).toList(),
        currentQuestionIndex: 0,
        isCompleted: false,
      );
    }
  }

  Future<void> submitAnswer(String answer) async {
    if (state.currentQuestionIndex >= state.questions.length) return;

    final currentQ = state.questions[state.currentQuestionIndex];
    state = state.copyWith(isLoading: true);

    try {
      final prompt = """
Question: ${currentQ.question}
User Answer: $answer

Rate this answer on a scale of 1-10 and provide brief constructive feedback (2 sentences max).
Output MUST be a strictly valid JSON object:
{
  "score": 8,
  "feedback": "Great explanation of your skills, but try to use more specific examples."
}
""";

      final messages = [
        {'role': 'system', 'content': 'You are an expert interviewer. Output only JSON.'},
        {'role': 'user', 'content': prompt},
      ];

      final response = await _aiService.getJsonCompletion(messages);
      
      final updatedQuestions = [...state.questions];
      updatedQuestions[state.currentQuestionIndex] = currentQ.copyWith(
        userAnswer: answer,
        score: response['score'] ?? 0,
        feedback: response['feedback'] ?? 'No feedback provided.',
      );

      final isLast = state.currentQuestionIndex == state.questions.length - 1;

      state = state.copyWith(
        isLoading: false,
        questions: updatedQuestions,
        currentQuestionIndex: isLast ? state.currentQuestionIndex : state.currentQuestionIndex + 1,
        isCompleted: isLast,
      );
    } catch (e) {
      // Fallback evaluation
      final updatedQuestions = [...state.questions];
      updatedQuestions[state.currentQuestionIndex] = currentQ.copyWith(
        userAnswer: answer,
        score: 7,
        feedback: "Solid answer! In a real interview, remember to use the STAR method (Situation, Task, Action, Result) to make your experience more impactful. (AI evaluation unavailable)",
      );

      final isLast = state.currentQuestionIndex == state.questions.length - 1;

      state = state.copyWith(
        isLoading: false,
        questions: updatedQuestions,
        currentQuestionIndex: isLast ? state.currentQuestionIndex : state.currentQuestionIndex + 1,
        isCompleted: isLast,
      );
    }
  }

  void reset() {
    state = const InterviewState();
  }
}

final interviewProvider = StateNotifierProvider<InterviewNotifier, InterviewState>((ref) {
  return InterviewNotifier(OpenRouterService());
});
