import 'package:cloud_firestore/cloud_firestore.dart';
import 'chat_message_model.dart';

class ChatSession {
  final String id;
  final String title;
  final List<ChatMessageModel> messages;
  final String currentPhase;
  final int onboardingStep;
  final DateTime lastActive;
  final Map<String, dynamic>? metadata;

  ChatSession({
    required this.id,
    required this.title,
    required this.messages,
    required this.currentPhase,
    required this.onboardingStep,
    required this.lastActive,
    this.metadata,
  });

  factory ChatSession.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatSession(
      id: doc.id,
      title: data['title'] ?? 'New Chat',
      messages: (data['messages'] as List?)
              ?.map((e) => ChatMessageModel.fromMap(e))
              .toList() ??
          [],
      currentPhase: data['currentPhase'] ?? 'onboarding',
      onboardingStep: data['onboardingStep'] ?? 1,
      lastActive: (data['lastActive'] as Timestamp?)?.toDate() ?? DateTime.now(),
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'messages': messages.map((e) => e.toMap()).toList(),
      'currentPhase': currentPhase,
      'onboardingStep': onboardingStep,
      'lastActive': FieldValue.serverTimestamp(),
      'metadata': metadata,
    };
  }
}
