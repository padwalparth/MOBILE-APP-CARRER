import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/chat_message.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/models/chat_session_model.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final chatRepositoryProvider = Provider<ChatRepositoryImpl>((ref) {
  return ChatRepositoryImpl();
});

class ChatState {
  final bool isLoading;
  final bool isStreaming;
  final List<ChatMessage> messages;
  final bool isMockInterview;
  final String? selectedChatId;
  final List<ChatSession> historicalSessions;
  final List<String> suggestedQuestions;

  const ChatState({
    this.isLoading = false,
    this.isStreaming = false,
    this.messages = const [],
    this.isMockInterview = false,
    this.selectedChatId,
    this.historicalSessions = const [],
    this.suggestedQuestions = const [],
  });

  ChatState copyWith({
    bool? isLoading,
    bool? isStreaming,
    List<ChatMessage>? messages,
    bool? isMockInterview,
    String? selectedChatId,
    List<ChatSession>? historicalSessions,
    List<String>? suggestedQuestions,
  }) {
    return ChatState(
      isLoading: isLoading ?? this.isLoading,
      isStreaming: isStreaming ?? this.isStreaming,
      messages: messages ?? this.messages,
      isMockInterview: isMockInterview ?? this.isMockInterview,
      selectedChatId: selectedChatId ?? this.selectedChatId,
      historicalSessions: historicalSessions ?? this.historicalSessions,
      suggestedQuestions: suggestedQuestions ?? this.suggestedQuestions,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final ChatRepositoryImpl _repository;
  final Ref _ref;

  ChatNotifier(this._repository, this._ref) : super(const ChatState()) {
    _init();
  }

  Future<void> _init() async {
    final user = _ref.read(authStateChangesProvider).value;
    final uid = user?.id ?? 'guest';
    
    // Start with welcome message
    final welcome = await _repository.startSession(uid);
    state = state.copyWith(messages: [welcome]);
    
    await loadHistoricalSessions();
  }

  Future<void> loadHistoricalSessions() async {
    final user = _ref.read(authStateChangesProvider).value;
    if (user == null) return;
    
    final sessions = await _repository.getSessions(user.id);
    state = state.copyWith(historicalSessions: sessions);
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final user = _ref.read(authStateChangesProvider).value;
    final uid = user?.id ?? 'guest';

    // 1. Add user message
    final userMsg = ChatMessage(
      id: DateTime.now().toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
      suggestedQuestions: [], // Reset suggestions
    );

    // 2. Check for escalation BEFORE AI processing/streaming
    final escalation = _repository.checkEscalation(text);
    if (escalation != null) {
      state = state.copyWith(
        messages: [...state.messages, escalation],
        isLoading: false,
      );
      await _persistSession();
      return;
    }

    try {
      // 2. Decide if we should stream (usually for freeform/interview phases)
      // For now, we'll try streaming by default for freeform text responses
      
      // Add placeholder for bot response
      final botMsgId = (DateTime.now().millisecondsSinceEpoch + 1).toString();
      final botPlaceholder = ChatMessage(
        id: botMsgId,
        text: '',
        isUser: false,
        timestamp: DateTime.now(),
      );
      
      state = state.copyWith(
        messages: [...state.messages, botPlaceholder],
        isStreaming: true,
        isLoading: false,
      );

      String fullResponse = "";
      
      await for (final chunk in _repository.streamMessage(text, uid: uid)) {
        fullResponse += chunk;
        
        // Update the last message text
        final updatedMessages = List<ChatMessage>.from(state.messages);
        final lastIdx = updatedMessages.length - 1;
        updatedMessages[lastIdx] = ChatMessage(
          id: botMsgId,
          text: _cleanSuggestions(fullResponse),
          isUser: false,
          timestamp: updatedMessages[lastIdx].timestamp,
          // If the engine returned special types during stream (unlikely but possible), 
          // we'd handle them here.
        );
        
        state = state.copyWith(messages: updatedMessages);
      }

      // 3. Finalize and extract suggestions
      final suggestions = _extractSuggestions(fullResponse);
      state = state.copyWith(
        isStreaming: false,
        suggestedQuestions: suggestions,
      );

      // 4. Persistence
      await _persistSession();
      
    } catch (e) {
      state = state.copyWith(
        isLoading: false, 
        isStreaming: false,
        messages: [...state.messages, ChatMessage(
          id: 'error',
          text: "Sorry, I lost my connection. 🔌 $e",
          isUser: false,
          timestamp: DateTime.now(),
        )]
      );
    }
  }

  String _cleanSuggestions(String text) {
    if (text.contains('[SUGGESTIONS]')) {
      return text.split('[SUGGESTIONS]')[0].trim();
    }
    return text;
  }

  List<String> _extractSuggestions(String text) {
    if (text.contains('[SUGGESTIONS]')) {
      final parts = text.split('[SUGGESTIONS]');
      if (parts.length > 1) {
        return parts[1]
            .split('|')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }
    }
    return [];
  }

  Future<void> _persistSession() async {
    final user = _ref.read(authStateChangesProvider).value;
    if (user == null) return;

    final sessionId = state.selectedChatId ?? DateTime.now().millisecondsSinceEpoch.toString();
    
    // Convert current messages to models for saving
    final messageModels = state.messages.map((m) => ChatMessageModel(
      id: m.id,
      text: m.text,
      isUser: m.isUser,
      timestamp: m.timestamp,
      messageType: m.messageType,
      careerTracks: m.careerTracks,
      quickReplies: m.quickReplies,
      roadmapMilestones: m.roadmapMilestones,
      skillGapResult: m.skillGapResult,
    )).toList();

    // Generate title from first non-onboarding user message
    String title = 'New Conversation';
    for (var m in state.messages) {
      if (m.isUser) {
        title = m.text.length > 30 ? '${m.text.substring(0, 30)}...' : m.text;
        break;
      }
    }

    final session = ChatSession(
      id: sessionId,
      title: title,
      messages: messageModels,
      currentPhase: 'freeform', // Should ideally pull from engine
      onboardingStep: 4,
      lastActive: DateTime.now(),
    );

    await _repository.saveSession(user.id, session);
    state = state.copyWith(selectedChatId: sessionId);
    await loadHistoricalSessions();
  }

  Future<void> createNewChat() async {
    state = const ChatState();
    await _init();
  }

  Future<void> selectSession(ChatSession session) async {
    state = state.copyWith(
      selectedChatId: session.id,
      messages: session.messages,
      isLoading: false,
      isStreaming: false,
      isMockInterview: false,
      suggestedQuestions: [],
    );
  }

  Future<void> toggleMockInterview() async {
    final newState = !state.isMockInterview;
    _repository.toggleMockInterview(newState);
    
    state = state.copyWith(isMockInterview: newState);

    if (newState) {
      await sendMessage("Start mock interview");
    } else {
      final msg = ChatMessage(
        id: DateTime.now().toString(),
        text: 'Mock interview mode disabled. Back to career advisor mode.',
        isUser: false,
        timestamp: DateTime.now(),
      );
      state = state.copyWith(messages: [...state.messages, msg]);
    }
  }

  Future<void> sendQuickReply(String reply) => sendMessage(reply);
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  return ChatNotifier(repository, ref);
});
