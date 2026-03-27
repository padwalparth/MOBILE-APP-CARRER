import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import 'pathway_iq_engine.dart';

class ChatRepositoryImpl implements ChatRepository {
  final PathwayIQEngine _engine;

  ChatRepositoryImpl({PathwayIQEngine? engine})
      : _engine = engine ?? PathwayIQEngine();

  /// Called on first load to get the welcome/onboarding message.
  Future<ChatMessage> startSession(String uid) async {
    await _engine.loadMemory(uid);
    return _engine.startSession();
  }

  @override
  Future<ChatMessage> sendMessage(String message,
      {required String uid, Map<String, dynamic>? userContext}) async {
    return await _engine.process(message, uid);
  }

  @override
  void toggleMockInterview(bool active) => _engine.toggleMockInterview(active);
}
