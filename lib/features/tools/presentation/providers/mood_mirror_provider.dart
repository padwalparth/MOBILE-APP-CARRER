import 'package:ai_career_guide/core/services/open_router_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MoodMirrorState {
  final bool isLoading;
  final List<Map<String, String>> chatHistory;
  final String? error;
  final String? selectedChatId;
  final String? userId;

  const MoodMirrorState({
    this.isLoading = false,
    this.chatHistory = const [
      {'role': 'ai', 'text': 'Hey there! I\'m MoodMirror. How are you honestly feeling today? Let\'s decode the vibe. 🫂'}
    ],
    this.error,
    this.selectedChatId,
    this.userId,
  });

  MoodMirrorState copyWith({
    bool? isLoading,
    List<Map<String, String>>? chatHistory,
    String? error,
    String? selectedChatId,
    String? userId,
  }) {
    return MoodMirrorState(
      isLoading: isLoading ?? this.isLoading,
      chatHistory: chatHistory ?? this.chatHistory,
      error: error,
      selectedChatId: selectedChatId ?? this.selectedChatId,
      userId: userId ?? this.userId,
    );
  }
}

class MoodMirrorNotifier extends StateNotifier<MoodMirrorState> {
  final OpenRouterService _aiService;

  MoodMirrorNotifier(this._aiService) : super(const MoodMirrorState());

  void setUserId(String? uid) {
    if (uid != state.userId) {
      state = state.copyWith(userId: uid, chatHistory: const [
        {'role': 'ai', 'text': 'Hey there! I\'m MoodMirror. How are you honestly feeling today? Let\'s decode the vibe. 🫂'}
      ], selectedChatId: null);
    }
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = {'role': 'user', 'text': text};
    final updatedHistory = [...state.chatHistory, userMessage];
    
    state = state.copyWith(
      isLoading: true,
      error: null,
      chatHistory: updatedHistory,
    );

    // Save user message to Firestore immediately if we have a session
    if (state.userId != null) {
      _saveToFirestore(updatedHistory);
    }

    try {
      // Specialized Demo Overrides
      if (text.toLowerCase().contains("burnt out") || text.toLowerCase().contains("depressed")) {
        final aiMessage = {'role': 'ai', 'text': "I hear you, and honestly, it's valid to feel this way. 🫂 Academic burnout isn't just about being tired; it's about your soul needing a reboot. \n\nAbhi thoda break lo. Don't touch those books for an hour. Go for a walk or just listen to your favorite banger. You're doing amazing, and one bad day doesn't define your entire journey. We'll figure this out together, okay? ✨"};
        final finalHistory = [...state.chatHistory, aiMessage];
        state = state.copyWith(isLoading: false, chatHistory: finalHistory);
        if (state.userId != null) _saveToFirestore(finalHistory);
        return;
      }

      final messages = [
        {
          'role': 'system', 
          'content': 'You are MoodMirror, a friendly Gen Z AI big sibling. Your tone is like a supportive college senior. Use a mix of English and Hinglish. Be empathetic, validate feelings first, then give brutally honest but warm advice. Keep it concise (max 4 sentences).'
        },
        {
          'role': 'user', 
          'content': state.chatHistory.map((m) => "${m['role'] == 'user' ? 'User' : 'MoodMirror'}: ${m['text']}").join('\n') + "\nUser: $text"
        }
      ];

      // 5-Second Timeout
      final response = await _aiService.getChatCompletion(messages).timeout(const Duration(seconds: 5));

      final aiMessage = {'role': 'ai', 'text': response};
      final finalHistory = [...state.chatHistory, aiMessage];
      
      state = state.copyWith(
        isLoading: false,
        chatHistory: finalHistory,
      );

      if (state.userId != null) {
        _saveToFirestore(finalHistory);
      }
    } catch (e) {
      final List<String> fallbacks = [
        "I'm here for you! Thoda sa break lo, sab theek ho jayega. It sounds like you're going through a lot. 🫂",
        "I hear you. Dealing with this kind of pressure is tough. You're doing better than you think. Stand strong! ✨",
        "That sounds like a heavy vibe. Thoda walk pe jao or listen to music. I'm always here to listen! 👂",
        "Honestly, that's valid. Don't be too hard on yourself. Every small step counts. Proud of you for opening up! ❤️",
      ];
      
      final randomFallback = fallbacks[DateTime.now().millisecond % fallbacks.length];
      final aiMessage = {'role': 'ai', 'text': randomFallback};
      final finalHistory = [...state.chatHistory, aiMessage];
      
      state = state.copyWith(
        isLoading: false,
        chatHistory: finalHistory,
      );
    }
  }

  Future<void> _saveToFirestore(List<Map<String, String>> history) async {
    final uid = state.userId;
    if (uid == null) return;

    try {
      if (state.selectedChatId == null) {
        // Create new session
        final firstMsg = history.firstWhere((m) => m['role'] == 'user')['text'] ?? 'New Chat';
        final docRef = await FirebaseFirestore.instance
            .collection('moodmirror')
            .doc(uid)
            .collection('history')
            .add({
          'title': firstMsg.length > 25 ? '${firstMsg.substring(0, 25)}...' : firstMsg,
          'messages': history,
          'createdAt': FieldValue.serverTimestamp(),
        });
        state = state.copyWith(selectedChatId: docRef.id);
      } else {
        // Update existing session
        await FirebaseFirestore.instance
            .collection('moodmirror')
            .doc(uid)
            .collection('history')
            .doc(state.selectedChatId)
            .update({
          'messages': history,
          'lastUpdatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (_) {}
  }

  Future<void> loadChat(String chatId) async {
    final uid = state.userId;
    if (uid == null) return;

    state = state.copyWith(isLoading: true);
    try {
      final doc = await FirebaseFirestore.instance
          .collection('moodmirror')
          .doc(uid)
          .collection('history')
          .doc(chatId)
          .get();
      
      if (doc.exists) {
        final data = doc.data()!;
        final messages = (data['messages'] as List).cast<Map<String, dynamic>>().map((m) {
          return m.map((k, v) => MapEntry(k.toString(), v.toString()));
        }).toList();
        
        state = state.copyWith(
          isLoading: false,
          chatHistory: messages,
          selectedChatId: chatId,
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to load chat: $e');
    }
  }

  void startNewChat() {
    state = state.copyWith(
      selectedChatId: null,
      chatHistory: const [
        {'role': 'ai', 'text': 'Hey there! I\'m MoodMirror. How are you honestly feeling today? Let\'s decode the vibe. 🫂'}
      ],
    );
  }

  void clearHistory() {
    state = const MoodMirrorState();
  }
}

final moodMirrorProvider = StateNotifierProvider<MoodMirrorNotifier, MoodMirrorState>((ref) {
  return MoodMirrorNotifier(OpenRouterService());
});

final moodMirrorHistoryProvider = StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  final user = ref.watch(authStateChangesProvider).value;
  if (user == null) return Stream.value([]);
  
  return FirebaseFirestore.instance
      .collection('moodmirror')
      .doc(user.id)
      .collection('history')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data(),
      }).toList());
});
