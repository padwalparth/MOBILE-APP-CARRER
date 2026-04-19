import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:speech_to_text/speech_to_text.dart' as speech_to_text;
import 'package:ai_career_guide/core/theme/colors.dart';
import 'package:ai_career_guide/features/bot/presentation/providers/chat_provider.dart';
import 'package:ai_career_guide/features/bot/domain/entities/chat_message.dart';
import 'package:ai_career_guide/features/bot/data/models/chat_session_model.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class BotScreen extends ConsumerStatefulWidget {
  const BotScreen({super.key});

  @override
  ConsumerState<BotScreen> createState() => _BotScreenState();
}

class _BotScreenState extends ConsumerState<BotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isListening = false;
  bool _counselorRequested = false;
  final speech_to_text.SpeechToText _speech = speech_to_text.SpeechToText();

  void _sendMessage([String? override]) {
    final text = override ?? _controller.text;
    if (text.trim().isEmpty) return;
    ref.read(chatProvider.notifier).sendMessage(text);
    _controller.clear();
    _scrollToBottom();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutQuart,
        );
      }
    });
  }

  Future<void> _toggleVoice() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
    } else {
      bool available = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            setState(() => _isListening = false);
          }
        },
        onError: (e) => setState(() => _isListening = false),
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(onResult: (result) {
          setState(() {
            _controller.text = result.recognizedWords;
          });
        });
      }
    }
  }

  void _requestCounselor() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Talk to a Counselor', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text('Would you like an expert counselor to review your conversation and guide you further?', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Not now', style: TextStyle(color: Colors.white70))),
          ElevatedButton(
            onPressed: () async {
              final user = ref.read(authStateChangesProvider).value;
              if (user != null) {
                await FirebaseFirestore.instance.collection('counselor_requests').add({
                  'userId': user.id,
                  'userName': user.name,
                  'userEmail': user.email,
                  'timestamp': FieldValue.serverTimestamp(),
                  'status': 'pending',
                  'sessionId': ref.read(chatProvider).selectedChatId,
                });
                setState(() {
                  _counselorRequested = true;
                });
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request sent! A counselor will reach out soon.')));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Yes, connect me'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);

    // Auto-scroll when messages change
    ref.listen(chatProvider, (_, next) {
      if (!next.isLoading) _scrollToBottom();
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context, chatState),
      drawer: _buildHistoryDrawer(context, chatState),
      body: Column(
        children: [
          if (chatState.isMockInterview) _buildInterviewBanner(),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              physics: const BouncingScrollPhysics(),
              itemCount: chatState.messages.length + (chatState.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == chatState.messages.length) {
                  return _buildTypingIndicator();
                }
                return _buildMessageItem(context, chatState.messages[index]);
              },
            ),
          ),
          if (chatState.suggestedQuestions.isNotEmpty && !chatState.isStreaming)
            _buildSuggestedQuestions(chatState.suggestedQuestions),
          _buildInputBar(context),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, dynamic chatState) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      centerTitle: false,
      titleSpacing: 0,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu_rounded, color: Colors.white),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PathwayIQ',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
              letterSpacing: -1.0,
            ),
          ),
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              const Text(
                'Professional AI sibling',
                style: TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w800, letterSpacing: 0.5),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(
            chatState.isMockInterview ? Icons.videocam_rounded : Icons.videocam_outlined,
            color: chatState.isMockInterview ? AppColors.error : Colors.white,
          ),
          tooltip: 'Mock Interview',
          onPressed: () => ref.read(chatProvider.notifier).toggleMockInterview(),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
          onPressed: () => ref.read(chatProvider.notifier).createNewChat(),
        ),
      ],
    );
  }

  Widget _buildInterviewBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      color: AppColors.error.withOpacity(0.1),
      child: Row(
        children: [
          const Icon(Icons.videocam_rounded, color: AppColors.error, size: 18),
          const SizedBox(width: 10),
          const Text(
            'MOCK INTERVIEW ACTIVE',
            style: TextStyle(
              color: AppColors.error,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close, size: 16, color: AppColors.error),
            onPressed: () => ref.read(chatProvider.notifier).toggleMockInterview(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -1);
  }

  Widget _buildHistoryDrawer(BuildContext context, dynamic chatState) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.glassBorder))),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 32),
                  const SizedBox(height: 12),
                  const Text('PATHWAYIQ HISTORY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 14)),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.add_rounded, color: AppColors.primary),
            title: const Text('New Conversation', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            onTap: () {
              ref.read(chatProvider.notifier).createNewChat();
              Navigator.pop(context);
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('RECENT CHATS', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: chatState.historicalSessions.length,
              itemBuilder: (context, index) {
                final session = chatState.historicalSessions[index];
                final isSelected = session.id == chatState.selectedChatId;
                
                return ListTile(
                  leading: Icon(Icons.chat_bubble_rounded, color: isSelected ? AppColors.accent : Colors.white24, size: 20),
                  title: Text(
                    session.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, fontSize: 14),
                  ),
                  onTap: () {
                    ref.read(chatProvider.notifier).selectSession(session);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestedQuestions(List<String> questions) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: questions.map((q) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              backgroundColor: AppColors.accent.withOpacity(0.1),
              side: const BorderSide(color: AppColors.accent, width: 0.5),
              label: Text(q, style: const TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w700)),
              onPressed: () => _sendMessage(q),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          )).toList(),
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.2);
  }

  Widget _buildMessageItem(BuildContext context, ChatMessage msg) {
    if (msg.isUser) return _buildUserBubble(context, msg);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBotBubble(context, msg),
        if (msg.messageType == MessageType.quickReplies && msg.quickReplies != null) _buildQuickReplies(msg.quickReplies!),
        if (msg.messageType == MessageType.careerTracks && msg.careerTracks != null) _buildCareerTrackCards(context, msg.careerTracks!),
        if (msg.messageType == MessageType.roadmapCard && msg.roadmapMilestones != null) _buildRoadmapCard(context, msg.roadmapMilestones!),
        if (msg.messageType == MessageType.counselorEscalation) _buildEscalationCard(context),
      ],
    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.05);
  }

  Widget _buildUserBubble(BuildContext context, ChatMessage msg) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(4),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Text(
          msg.text,
          style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.05);
  }

  Widget _buildBotBubble(BuildContext context, ChatMessage msg) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            margin: const EdgeInsets.only(top: 8, right: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 18),
          ),
          Flexible(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(24),
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: _buildFormattedText(context, msg.text),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormattedText(BuildContext context, String text) {
    final baseStyle = TextStyle(
      color: Colors.white.withOpacity(0.95),
      fontSize: 15,
      height: 1.6,
      fontWeight: FontWeight.w400,
    );

    final spans = <TextSpan>[];
    final regex = RegExp(r'(?:\*\*|__)(.+?)(?:\*\*|__)');
    int last = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > last) {
        spans.add(TextSpan(text: text.substring(last, match.start), style: baseStyle));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: baseStyle.copyWith(fontWeight: FontWeight.w800, color: AppColors.accent),
      ));
      last = match.end;
    }
    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last), style: baseStyle));
    }

    return RichText(text: TextSpan(children: spans.isEmpty ? [TextSpan(text: text, style: baseStyle)] : spans));
  }

  Widget _buildQuickReplies(List<String> replies) {
    return Padding(
      padding: const EdgeInsets.only(left: 44, bottom: 8, top: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: replies.map((reply) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              backgroundColor: AppColors.surface,
              side: BorderSide(color: AppColors.primary.withOpacity(0.3)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              label: Text(reply, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13)),
              onPressed: () => _sendMessage(reply),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          )).toList(),
        ),
      ),
    );
  }

  Widget _buildCareerTrackCards(BuildContext context, List<CareerTrack> tracks) {
    return Padding(
      padding: const EdgeInsets.only(left: 44, top: 12, bottom: 8),
      child: SizedBox(
        height: 220,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: tracks.length,
          separatorBuilder: (_, __) => const SizedBox(width: 16),
          itemBuilder: (context, i) => _buildTrackCard(context, tracks[i]),
        ),
      ),
    );
  }

  Widget _buildTrackCard(BuildContext context, CareerTrack track) {
    return Container(
      width: 210,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(track.emoji, style: const TextStyle(fontSize: 28)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(track.trackType.toUpperCase(), style: const TextStyle(fontSize: 9, color: AppColors.primary, fontWeight: FontWeight.w900, letterSpacing: 1)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(track.name, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
          const SizedBox(height: 4),
          Text(track.salaryRange, style: const TextStyle(color: AppColors.success, fontSize: 13, fontWeight: FontWeight.w700)),
          const Spacer(),
          ElevatedButton(
            onPressed: () => context.push('/career-insight', extra: track),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              minimumSize: const Size(double.infinity, 36),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('View Insight', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildRoadmapCard(BuildContext context, List<RoadmapMilestone> milestones) {
    return Padding(
      padding: const EdgeInsets.only(left: 44, top: 12, bottom: 8, right: 8),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: ExpansionTile(
          shape: const RoundedRectangleBorder(side: BorderSide.none),
          collapsedBackgroundColor: Colors.transparent,
          backgroundColor: Colors.transparent,
          title: const Text('Career Roadmap', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
          subtitle: Text('${milestones.length} milestones', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          leading: const Icon(Icons.route_rounded, color: AppColors.accent),
          children: milestones.map((m) => _buildMilestoneTile(m)).toList(),
        ),
      ),
    );
  }

  Widget _buildMilestoneTile(RoadmapMilestone milestone) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 5, right: 12),
            decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(milestone.month.toUpperCase(), style: const TextStyle(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text(milestone.task, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(milestone.why, style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 44, top: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DotIndicator(delay: 0),
              const SizedBox(width: 4),
              _DotIndicator(delay: 200),
              const SizedBox(width: 4),
              _DotIndicator(delay: 400),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
      decoration: BoxDecoration(color: AppColors.background, border: Border(top: BorderSide(color: AppColors.glassBorder))),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            GestureDetector(
              onTap: _toggleVoice,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isListening ? AppColors.error.withOpacity(0.1) : AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: _isListening ? AppColors.error : AppColors.glassBorder),
                ),
                child: Icon(_isListening ? Icons.mic_rounded : Icons.mic_none_rounded, color: _isListening ? AppColors.error : AppColors.textSecondary, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _controller,
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
                  fontSize: 16,
                ),
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  hintText: 'Ask your older sibling...',
                  hintStyle: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark ? AppColors.textSecondary : AppColors.textSecondaryLight,
                    fontSize: 15,
                  ),
                  fillColor: Theme.of(context).brightness == Brightness.dark ? AppColors.surface : AppColors.surfaceLight,
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide(
                      color: Theme.of(context).brightness == Brightness.dark ? AppColors.glassBorder : Colors.grey.shade300,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide(
                      color: Theme.of(context).brightness == Brightness.dark ? AppColors.glassBorder : Colors.grey.shade300,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
                maxLines: 4,
                minLines: 1,
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _sendMessage,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEscalationCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 44, top: 12, bottom: 8, right: 20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.accent.withOpacity(0.2),
              AppColors.surface,
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.accent.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
          ],
        ),
        child: Column(
          children: [
            const Icon(Icons.support_agent_rounded, color: AppColors.accent, size: 40),
            const SizedBox(height: 16),
            const Text(
              'EXPERTS ARE READY',
              style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 2),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sometimes human intuition is the best guide. Would you like a professional to step in?',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _counselorRequested ? null : _requestCounselor,
              style: ElevatedButton.styleFrom(
                backgroundColor: _counselorRequested ? Colors.white12 : AppColors.accent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                _counselorRequested ? 'REQUEST SENT' : 'CONNECT WITH COUNSELOR', 
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DotIndicator extends StatefulWidget {
  final int delay;
  const _DotIndicator({required this.delay, super.key});

  @override
  State<_DotIndicator> createState() => _DotIndicatorState();
}

class _DotIndicatorState extends State<_DotIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..repeat(reverse: true);
    _anim = Tween(begin: 0.4, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: _DotIndicatorCurve()));
    Future.delayed(Duration(milliseconds: widget.delay), () { if (mounted) _ctrl.forward(); });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.textSecondary, shape: BoxShape.circle)),
    );
  }
}

class _DotIndicatorCurve extends Curve {
  @override
  double transformInternal(double t) => t;
}
