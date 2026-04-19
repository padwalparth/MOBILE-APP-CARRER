import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_animate/flutter_animate.dart';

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
    
    final List<ChatMessage> mappedHistory = state.chatHistory.map((m) {
      return ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: m['text']!,
        isUser: m['role'] == 'user',
        timestamp: DateTime.now(),
      );
    }).toList();

    await PdfExportService.generateCareerReport(
      userName: user?.name ?? 'Gen Z Legend',
      goal: 'Mood Decoding Session',
      messages: mappedHistory,
    );
  }

  Widget _buildHistoryDrawer(BuildContext context, AsyncValue<List<Map<String, dynamic>>> historyAsync) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.glassBorder)),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history_rounded, color: AppColors.primary, size: 32),
                  const SizedBox(height: 12),
                  Text(
                    'YOUR CHATS',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.add_rounded, color: AppColors.primary),
            title: const Text('New Chat', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onTap: () {
              ref.read(moodMirrorProvider.notifier).startNewChat();
              Navigator.pop(context);
            },
          ),
          const Divider(color: AppColors.glassBorder),
          Expanded(
            child: historyAsync.when(
              data: (history) => history.isEmpty 
                ? Center(child: Text('No history yet. Start a vibe check!', style: TextStyle(color: Colors.white.withAlpha(100), fontSize: 12)))
                : ListView.builder(
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final chat = history[index];
                      final isSelected = ref.watch(moodMirrorProvider).selectedChatId == chat['id'];
                      return ListTile(
                        selected: isSelected,
                        selectedTileColor: AppColors.primary.withAlpha(20),
                        title: Text(
                          chat['title'] ?? 'Untitled Chat',
                          style: TextStyle(
                            color: isSelected ? AppColors.primary : Colors.white.withAlpha(200),
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          _formatTimestamp(chat['createdAt']),
                          style: TextStyle(color: Colors.white.withAlpha(80), fontSize: 10),
                        ),
                        onTap: () {
                          ref.read(moodMirrorProvider.notifier).loadChat(chat['id']);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
              error: (e, _) => Center(child: Text('Error loading history', style: const TextStyle(color: AppColors.error))),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return '';
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      return '${date.day}/${date.month} · ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authStateChangesProvider).value;
      if (user != null) {
        ref.read(moodMirrorProvider.notifier).setUserId(user.id);
      }
    });
  }

  Widget _buildStarterChip(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ActionChip(
        label: Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.surface,
        side: BorderSide(color: AppColors.primary.withOpacity(0.3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onPressed: () {
          ref.read(moodMirrorProvider.notifier).sendMessage(text);
          _scrollToBottom();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(moodMirrorProvider);
    final historyAsync = ref.watch(moodMirrorHistoryProvider);

    ref.listen(moodMirrorProvider, (_, next) {
      if (!next.isLoading) _scrollToBottom();
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: _buildHistoryDrawer(context, historyAsync),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Column(
          children: [
            Text('MOOD MIRROR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 2)),
            Text('DECODE YOUR EMOTIONS', style: TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
          ],
        ),
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 20),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 20),
            onPressed: _exportChat,
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 20),
            onPressed: () => ref.read(moodMirrorProvider.notifier).startNewChat(),
          )
        ],
      ),
      body: Column(
        children: [
          if (state.error != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Text(state.error!, style: const TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          
          Container(
             width: double.infinity,
             padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
             color: AppColors.primary.withOpacity(0.05),
             child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.lock_outline_rounded, size: 14, color: Colors.white.withOpacity(0.3)),
                   const SizedBox(width: 10),
                   Text('END-TO-END PRIVATE COMPASSIONATE AI', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1, color: Colors.white.withOpacity(0.4))),
                ],
             )
          ),

          // Starter Questions Chips
          if (state.chatHistory.length <= 1)
            Container(
              height: 50,
              margin: const EdgeInsets.only(top: 16),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildStarterChip("How to deal with exam stress?"),
                  _buildStarterChip("How to talk to my parents about career?"),
                  _buildStarterChip("I am feeling burnt out."),
                  _buildStarterChip("Is it normal to feel lost?"),
                  _buildStarterChip("Analyze a tough conversation."),
                ],
              ),
            ),

          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              physics: const BouncingScrollPhysics(),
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
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 20),
          ),
          border: isUser ? null : Border.all(color: AppColors.glassBorder),
          boxShadow: [
             BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))
          ],
        ),
        child: isUser 
          ? Text(text, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500, height: 1.4))
          : _parseMarkdown(text),
      ).animate().fadeIn(duration: 400.ms).slideX(begin: isUser ? 0.1 : -0.1),
    );
  }

  Widget _buildTypingIndicator(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: const SizedBox(
          width: 30,
          height: 15,
          child: Center(
             child: LinearProgressIndicator(color: AppColors.primary, minHeight: 1.5),
          ),
        ),
      ),
    ).animate().fadeIn();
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
        
        final boldRegex = RegExp(r'(?:\*\*|__)(.+?)(?:\*\*|__)');
        int lastIndex = 0;
        for (final match in boldRegex.allMatches(line)) {
            if (match.start > lastIndex) {
              spans.add(TextSpan(text: line.substring(lastIndex, match.start)));
            }
            spans.add(TextSpan(text: match.group(1), style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.secondary)));
            lastIndex = match.end;
        }
        if (lastIndex < line.length) {
            spans.add(TextSpan(text: line.substring(lastIndex)));
        }
        spans.add(const TextSpan(text: '\n'));
    }
    return RichText(text: TextSpan(style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 15, height: 1.5, fontWeight: FontWeight.w500), children: spans));
  }

  Widget _buildInputBar(BuildContext context, bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.glassBorder)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: TextField(
                  controller: _controller,
                  maxLines: 4,
                  minLines: 1,
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black, 
                    fontSize: 15
                  ),
                  cursorColor: AppColors.primary,
                  textInputAction: TextInputAction.send,
                  decoration: InputDecoration(
                    hintText: 'Share your thoughts...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                onPressed: isLoading ? null : _send,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
