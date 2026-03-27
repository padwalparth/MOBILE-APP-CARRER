import '../entities/chat_message.dart';

abstract class ChatRepository {
  Future<ChatMessage> sendMessage(String message, {required String uid, Map<String, dynamic>? userContext});
  void toggleMockInterview(bool active);
}
