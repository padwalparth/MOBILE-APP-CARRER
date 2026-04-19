import '../entities/chat_message.dart';
import '../../data/models/chat_session_model.dart';

abstract class ChatRepository {
  Future<ChatMessage> sendMessage(String message, {required String uid, String? sessionId, Map<String, dynamic>? userContext});
  Stream<String> streamMessage(String message, {required String uid, String? sessionId, Map<String, dynamic>? userContext});
  void toggleMockInterview(bool active);
  ChatMessage? checkEscalation(String message);
  
  // Session management
  Future<List<ChatSession>> getSessions(String uid);
  Future<void> saveSession(String uid, ChatSession session);
  Future<void> deleteSession(String uid, String sessionId);
}
