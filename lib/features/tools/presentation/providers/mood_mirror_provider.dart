import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/open_router_service.dart';

class MoodMirrorState {
  final bool isLoading;
  final List<Map<String, String>> chatHistory;
  final String? error;

  const MoodMirrorState({
    this.isLoading = false,
    this.chatHistory = const [
      {'role': 'ai', 'text': 'Hey there! I\'m MoodMirror. How are you honestly feeling today? Let\'s decode the vibe. 🫂'}
    ],
    this.error,
  });

  MoodMirrorState copyWith({
    bool? isLoading,
    List<Map<String, String>>? chatHistory,
    String? error,
  }) {
    return MoodMirrorState(
      isLoading: isLoading ?? this.isLoading,
      chatHistory: chatHistory ?? this.chatHistory,
      error: error,
    );
  }
}

class MoodMirrorNotifier extends StateNotifier<MoodMirrorState> {
  final OpenRouterService _aiService;

  MoodMirrorNotifier(this._aiService) : super(const MoodMirrorState());

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = {'role': 'user', 'text': text};
    state = state.copyWith(
      isLoading: true,
      error: null,
      chatHistory: [...state.chatHistory, userMessage],
    );

    try {
      final prompt = '''
You are MoodMirror, a highly empathetic, Gen-Z friendly emotional intelligence AI.
Your goal is to help students navigate stress, relationship issues, academic pressure, and emotional confusion.

Tone: Warm, non-judgmental, slightly informal but deeply respectful. Like an emotionally intelligent older sibling.
Format: Keep responses concise (3-5 sentences max unless explaining a concept). Always validate their feelings first before offering a reframe or advice.

The conversation so far:
${state.chatHistory.map((m) => "${m['role'] == 'user' ? 'User' : 'MoodMirror'}: ${m['text']}").join('\n')}
User: $text
''';

      final response = await _aiService.getChatCompletion([
        {'role': 'system', 'content': 'You are MoodMirror, a warm emotional intelligence and relationship advisor AI.'},
        {'role': 'user', 'content': prompt}
      ]);

      final aiMessage = {'role': 'ai', 'text': response};
      
      state = state.copyWith(
        isLoading: false,
        chatHistory: [...state.chatHistory, aiMessage],
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Connection dropped. Take a deep breath and try again! ($e)',
      );
    }
  }

  void clearHistory() {
    state = const MoodMirrorState();
  }
}

final moodMirrorProvider = StateNotifierProvider<MoodMirrorNotifier, MoodMirrorState>((ref) {
  return MoodMirrorNotifier(OpenRouterService());
});
