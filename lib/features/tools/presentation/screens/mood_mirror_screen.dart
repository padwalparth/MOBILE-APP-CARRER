import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ai_career_guide/core/theme/colors.dart';
import 'package:ai_career_guide/features/tools/presentation/providers/mood_mirror_provider.dart';
import 'package:ai_career_guide/core/services/pdf_export_service.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';
import 'package:ai_career_guide/features/bot/domain/entities/chat_message.dart';

class MoodMirrorScreen extends ConsumerStatefulWidget {
  const MoodMirrorScreen({super.key});

  @override
  ConsumerState<MoodMirrorScreen> createState() => _MoodMirrorScreenState();
}

class _MoodMirrorScreenState extends ConsumerState<MoodMirrorScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send() {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    ref.read(moodMirrorProvider.notifier).sendMessage(text);
    _controller.clear();
    _scrollToBottom();
  }

  Future<void> _exportChat() async {
    final state = ref.read(moodMirrorProvider);
    final user = ref.read(authStateChangesProvider).value;
    
    // Convert map history to ChatMessage list for the PDF service
    final List<ChatMessage> mappedHistory = state.chatHistory.map((m) {
      return ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: m['text']!,
        isUser: m['role'] == 'user',
        timestamp: DateTime.now(),
      );
    }).toList();

    await PdfExportService.generateCareerReport(
      userName: user?.name ?? 'Student',
      goal: 'Emotional Processing via MoodMirror',
      messages: mappedHistory,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(moodMirrorProvider);

    ref.listen(moodMirrorProvider, (_, next) {
      if (!next.isLoading) _scrollToBottom();
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Soft light background
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)], // Indigo/Purple gradient
            ),
          ),
        ),
        title: const Column(
          children: [
            Text('Mood Mirror 🫀', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            Text('Decode the Vibe', style: TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined, color: Colors.white),
            tooltip: 'Export Conversation',
            onPressed: _exportChat,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Clear Chat',
            onPressed: () => ref.read(moodMirrorProvider.notifier).clearHistory(),
          )
        ],
      ),
      body: Column(
        children: [
          if (state.error != null)
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.redAccent.withValues(alpha: 0.1),
              child: Text(state.error!, style: const TextStyle(color: Colors.redAccent)),
            ),
          
          // Mood check Banner
          Container(
             width: double.infinity,
             padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
             color: const Color(0xFF4A00E0).withValues(alpha: 0.05),
             child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.privacy_tip_outlined, size: 14, color: AppColors.textSecondaryLight),
                   SizedBox(width: 8),
                   Text('This space is safe, private, and non-judgmental.', style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight)),
                ],
             )
          ),

          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: state.chatHistory.length + (state.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == state.chatHistory.length) {
                   return _buildTypingIndicator(context);
                }
                final msg = state.chatHistory[index];
                final isUser = msg['role'] == 'user';
                return _buildMessageBubble(context, msg['text']!, isUser);
              },
            ),
          ),
          _buildInputBar(context, state.isLoading),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(BuildContext context, String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF4A00E0) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          boxShadow: [
             if (!isUser) BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2))
          ],
        ),
        child: isUser 
          ? Text(text, style: const TextStyle(color: Colors.white, fontSize: 14))
          : _parseMarkdown(text),
      ),
    );
  }

  Widget _buildTypingIndicator(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
             BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2))
          ],
        ),
        child: const SizedBox(
          width: 40,
          height: 20,
          child: Center(
             child: LinearProgressIndicator(color: Color(0xFF4A00E0), minHeight: 2),
          ),
        ),
      ),
    );
  }

  Widget _parseMarkdown(String text) {
    final spans = <InlineSpan>[];
    final lines = text.split('\n');
    for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trim().isEmpty) {
           spans.add(const TextSpan(text: '\n'));
           continue;
        }
        
        final boldRegex = RegExp(r'\*\*(.*?)\*\*');
        int lastIndex = 0;
        for (final match in boldRegex.allMatches(line)) {
            if (match.start > lastIndex) {
              spans.add(TextSpan(text: line.substring(lastIndex, match.start)));
            }
            spans.add(TextSpan(text: match.group(1), style: const TextStyle(fontWeight: FontWeight.bold)));
            lastIndex = match.end;
        }
        if (lastIndex < line.length) {
            spans.add(TextSpan(text: line.substring(lastIndex)));
        }
        spans.add(const TextSpan(text: '\n'));
    }
    return RichText(text: TextSpan(style: const TextStyle(color: Color(0xFF333333), fontSize: 14, height: 1.5), children: spans));
  }

  Widget _buildInputBar(BuildContext context, bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.withValues(alpha: 0.2))),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                maxLines: 4,
                minLines: 1,
                textInputAction: TextInputAction.send,
                decoration: InputDecoration(
                  hintText: 'I feel...',
                  filled: true,
                  fillColor: const Color(0xFFF8F9FA),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFF4A00E0),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_upward_rounded, color: Colors.white),
                onPressed: isLoading ? null : _send,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
