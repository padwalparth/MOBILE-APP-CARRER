import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_career_guide/core/theme/colors.dart';
import 'package:ai_career_guide/features/bot/data/models/chat_message_model.dart';
import 'package:ai_career_guide/features/bot/data/models/chat_session_model.dart';
import 'package:ai_career_guide/features/bot/domain/entities/chat_message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class CounselorSessionView extends ConsumerWidget {
  final String userId;
  final String sessionId;

  const CounselorSessionView({
    super.key,
    required this.userId,
    required this.sessionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (userId.isEmpty || sessionId.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(backgroundColor: AppColors.background),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
              const SizedBox(height: 16),
              const Text('Session details unavailable.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                'User ID: $userId\nSession ID: $sessionId',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white24, fontSize: 10),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Back to Dashboard', style: TextStyle(color: AppColors.primary)),
              ),
            ],
          ),
        ),
      );
    }

    // Demo Data Injection for Presentation
    if (sessionId.startsWith('s')) {
       final demoSession = _getDemoSession(sessionId);
       return _buildChatInterface(context, demoSession);
    }

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('chat_sessions')
          .doc(sessionId)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }

        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(backgroundColor: AppColors.background),
            body: const Center(child: Text('Session history not found.', style: TextStyle(color: Colors.white))),
          );
        }

        final session = ChatSession.fromFirestore(snapshot.data!);
        return _buildChatInterface(context, session);
      },
    );
  }

  ChatSession _getDemoSession(String sessionId) {
    List<ChatMessage> messages = [];
    String title = "Career Guidance";

    if (sessionId == 's1') {
      title = "Engineering Choice";
      messages = [
        ChatMessageModel(id: 'm1', isUser: true, text: 'Hi, I got offers from IIT Bombay (Data Science) and ICT Mumbai (Chemical). Which one has better ROI?', timestamp: DateTime.now()),
        ChatMessageModel(id: 'm2', isUser: false, text: 'Both are stellar. If you enjoy coding and high-growth tech startups, IIT Bombay is unbeatable. However, ICT is globally ranked #4 for Chemical Engineering research.', timestamp: DateTime.now()),
        ChatMessageModel(id: 'm3', isUser: true, text: 'I am leaning towards Data Science. What skills should I focus on?', timestamp: DateTime.now()),
        ChatMessageModel(id: 'm4', isUser: false, text: 'Focus on Linear Algebra, Statistics, and Python. Join the IIT-B Web & Coding Club early!', timestamp: DateTime.now()),
      ];
    } else if (sessionId == 's2') {
      title = "Design Strategy";
      messages = [
        ChatMessageModel(id: 'm5', isUser: true, text: 'I read "The Design of Everyday Things". How do I build a portfolio?', timestamp: DateTime.now()),
        ChatMessageModel(id: 'm6', isUser: false, text: 'Great start! Focus on the concepts of "Affordance" and "Signifiers". Start a case study on a bad physical product and how you would fix it.', timestamp: DateTime.now()),
        ChatMessageModel(id: 'm7', isUser: true, text: 'Should I learn Figma or Sketch?', timestamp: DateTime.now()),
        ChatMessageModel(id: 'm8', isUser: false, text: 'Figma is the industry standard now. Start by redesigning a simple app like a Calculator or Notes app.', timestamp: DateTime.now()),
      ];
    } else {
      title = "Foundation Roadmap";
      messages = [
        ChatMessageModel(id: 'm9', isUser: true, text: 'How do I start preparing for UPSC alongside my BCA?', timestamp: DateTime.now()),
        ChatMessageModel(id: 'm10', isUser: false, text: 'Consistency is key. Dedicate 2 hours daily to NCERTs of History and Geography. Use Drishti IAS for current affairs summaries.', timestamp: DateTime.now()),
      ];
    }

    return ChatSession(
      id: sessionId,
      title: title,
      messages: List<ChatMessageModel>.from(messages),
      currentPhase: 'guidance',
      onboardingStep: 5,
      lastActive: DateTime.now().subtract(const Duration(days: 1)),
    );
  }

  Widget _buildChatInterface(BuildContext context, ChatSession session) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(session.title, style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 16)),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: AppColors.primary.withOpacity(0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('SESSION AUDIT LOG', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 2)),
                const SizedBox(height: 4),
                Text('Last Active: ${DateFormat('MMM d, h:mm a').format(session.lastActive)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              reverse: false,
              itemCount: session.messages.length,
              itemBuilder: (context, index) {
                final msg = session.messages[index];
                return _buildMessageBubble(msg);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(dynamic msg) {
    final isUser = msg.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: isUser ? null : Border.all(color: AppColors.glassBorder),
        ),
        child: Text(
          msg.text,
          style: TextStyle(color: isUser ? Colors.white : Colors.white.withOpacity(0.9), fontSize: 14, height: 1.4),
        ),
      ),
    );
  }
}
