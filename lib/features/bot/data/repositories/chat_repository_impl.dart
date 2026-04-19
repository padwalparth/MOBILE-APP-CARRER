import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../models/chat_session_model.dart';
import 'pathway_iq_engine.dart';

class ChatRepositoryImpl implements ChatRepository {
  final PathwayIQEngine _engine;
  final FirebaseFirestore _firestore;

  ChatRepositoryImpl({PathwayIQEngine? engine, FirebaseFirestore? firestore})
      : _engine = engine ?? PathwayIQEngine(),
        _firestore = firestore ?? FirebaseFirestore.instance;

  /// Called on first load to get the welcome/onboarding message.
  Future<ChatMessage> startSession(String uid) async {
    await _engine.loadMemory(uid);
    return _engine.startSession();
  }

  @override
  Future<ChatMessage> sendMessage(String message,
      {required String uid, String? sessionId, Map<String, dynamic>? userContext}) async {
    // If we have a session ID, we could load it first, but usually the provider 
    // keeps the engine instance alive with the right state.
    return await _engine.process(message, uid);
  }

  @override
  Stream<String> streamMessage(String message,
      {required String uid, String? sessionId, Map<String, dynamic>? userContext}) {
    return _engine.streamFreeform(message);
  }

  @override
  void toggleMockInterview(bool active) => _engine.toggleMockInterview(active);

  @override
  ChatMessage? checkEscalation(String message) => _engine.checkEscalation(message);

  // --- Session Management ---

  @override
  Future<List<ChatSession>> getSessions(String uid) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('chat_sessions')
        .orderBy('lastActive', descending: true)
        .get();
    
    return snapshot.docs.map((doc) => ChatSession.fromFirestore(doc)).toList();
  }

  @override
  Future<void> saveSession(String uid, ChatSession session) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('chat_sessions')
        .doc(session.id)
        .set(session.toMap());
  }

  @override
  Future<void> deleteSession(String uid, String sessionId) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('chat_sessions')
        .doc(sessionId)
        .delete();
  }
}
