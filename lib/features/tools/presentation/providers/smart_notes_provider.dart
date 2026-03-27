import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/open_router_service.dart';

class SmartNotesState {
  final bool isLoading;
  final List<Map<String, String>> chatHistory;
  final String? error;

  const SmartNotesState({
    this.isLoading = false,
    this.chatHistory = const [
      {'role': 'ai', 'text': 'Hi! Paste your class notes and I’ll summarize and tag them for you.'}
    ],
    this.error,
  });

  SmartNotesState copyWith({
    bool? isLoading,
    List<Map<String, String>>? chatHistory,
    String? error,
  }) {
    return SmartNotesState(
      isLoading: isLoading ?? this.isLoading,
      chatHistory: chatHistory ?? this.chatHistory,
      error: error,
    );
  }
}

class SmartNotesNotifier extends StateNotifier<SmartNotesState> {
  final OpenRouterService _aiService;

  SmartNotesNotifier(this._aiService) : super(const SmartNotesState());

  Future<void> summarizeNotes(String notes) async {
    if (notes.trim().isEmpty) return;

    final userMessage = {'role': 'user', 'text': notes};
    state = state.copyWith(
      isLoading: true,
      error: null,
      chatHistory: [...state.chatHistory, userMessage],
    );

    try {
      final prompt = '''
You are SmartNotes AI. Summarize the following class notes into 3-5 concise bullet points and extract 3 relevant tags.

Output format:
✅ Summary:
- Point 1
- Point 2
- Point 3

🏷️ Tags: [Tag1, Tag2, Tag3]

Notes to summarize:
$notes
''';

      final response = await _aiService.getChatCompletion([
        {'role': 'system', 'content': 'You are a helpful study assistant that summarizes and tags notes.'},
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
        error: 'Failed to summarize notes: $e',
      );
    }
  }

  void clearHistory() {
    state = const SmartNotesState();
  }
}

final smartNotesProvider = StateNotifierProvider<SmartNotesNotifier, SmartNotesState>((ref) {
  return SmartNotesNotifier(OpenRouterService());
});
