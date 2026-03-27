import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/chat_message.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final chatRepositoryProvider = Provider<ChatRepositoryImpl>((ref) {
  return ChatRepositoryImpl();
});

class ChatState {
  final bool isLoading;
  final List<ChatMessage> messages;
  final bool isMockInterview;
  final String? selectedChatId;
  final List<Map<String, dynamic>> historicalSessions;

  const ChatState({
    this.isLoading = false,
    this.messages = const [],
    this.isMockInterview = false,
    this.selectedChatId,
    this.historicalSessions = const [],
  });

  ChatState copyWith({
    bool? isLoading,
    List<ChatMessage>? messages,
    bool? isMockInterview,
    String? selectedChatId,
    List<Map<String, dynamic>>? historicalSessions,
  }) {
    return ChatState(
      isLoading: isLoading ?? this.isLoading,
      messages: messages ?? this.messages,
      isMockInterview: isMockInterview ?? this.isMockInterview,
      selectedChatId: selectedChatId ?? this.selectedChatId,
      historicalSessions: historicalSessions ?? this.historicalSessions,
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
    final welcome = await _repository.startSession(uid);
    state = state.copyWith(messages: [welcome]);
    _loadHistoricalSessions(uid);
  }

  void _loadHistoricalSessions(String uid) {
    if (uid == 'guest') return;
    
    FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('chat_sessions')
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      final sessions = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
      if (mounted) {
        state = state.copyWith(historicalSessions: sessions);
      }
    });
  }

  Future<void> _saveSessionToFirestore() async {
    final user = _ref.read(authStateChangesProvider).value;
    if (user == null) return;

    final uid = user.id;
    final chatId = state.selectedChatId ?? DateTime.now().millisecondsSinceEpoch.toString();
    
    if (state.selectedChatId == null) {
      state = state.copyWith(selectedChatId: chatId);
    }

    final title = state.messages.length > 1 ? state.messages[1].text : 'New Conversation';
    final truncatedTitle = title.length > 30 ? '${title.substring(0, 30)}...' : title;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('chat_sessions')
          .doc(chatId)
          .set({
        'title': truncatedTitle,
        'updatedAt': FieldValue.serverTimestamp(),
        'messages': state.messages.map((m) => {
          'id': m.id,
          'text': m.text,
          'isUser': m.isUser,
          'timestamp': m.timestamp.toIso8601String(),
          'messageType': m.messageType.toString(),
        }).toList(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessage(
      id: DateTime.now().toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
    );

    try {
      final user = _ref.read(authStateChangesProvider).value;
      final uid = user?.id ?? 'guest';
      final response = await _repository.sendMessage(text, uid: uid);
      state = state.copyWith(
        messages: [...state.messages, response],
        isLoading: false,
      );
      _saveSessionToFirestore();
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Lets the user tap a quick-reply chip — same as typing it.
  Future<void> sendQuickReply(String reply) => sendMessage(reply);

  Future<void> toggleMockInterview() async {
    final newState = !state.isMockInterview;
    _repository.toggleMockInterview(newState);
    
    state = state.copyWith(isMockInterview: newState);

    if (newState) {
      // Trigger initial recruiter greeting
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

  void clearChat() {
    state = const ChatState();
    _init(); // Will fetch historical sessions automatically on re-init
  }

  void loadSession(String sessionId, List<dynamic> previousMessages) {
    final parsedMessages = previousMessages.map((m) => ChatMessage(
      id: m['id'],
      text: m['text'],
      isUser: m['isUser'],
      timestamp: DateTime.parse(m['timestamp']),
    )).toList();
    
    state = state.copyWith(
      selectedChatId: sessionId,
      messages: parsedMessages,
      isMockInterview: false,
    );
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  return ChatNotifier(repository, ref);
});
