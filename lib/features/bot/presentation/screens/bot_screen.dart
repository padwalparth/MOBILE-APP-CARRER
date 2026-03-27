import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_career_guide/core/theme/colors.dart';
import 'package:ai_career_guide/features/bot/presentation/providers/chat_provider.dart';
import 'package:ai_career_guide/features/bot/domain/entities/chat_message.dart';
import 'package:ai_career_guide/core/services/pdf_export_service.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';

class BotScreen extends ConsumerStatefulWidget {
  const BotScreen({super.key});

  @override
  ConsumerState<BotScreen> createState() => _BotScreenState();
}

class _BotScreenState extends ConsumerState<BotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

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
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);

    // Auto-scroll when messages change
    ref.listen(chatProvider, (_, next) {
      if (!next.isLoading) _scrollToBottom();
    });

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(context, chatState),
      drawer: _buildHistoryDrawer(context, chatState),
      body: Column(
        children: [
          if (chatState.isMockInterview) _buildInterviewBanner(),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: chatState.messages.length + (chatState.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == chatState.messages.length) {
                  return _buildTypingIndicator();
                }
                return _buildMessageItem(context, chatState.messages[index]);
              },
            ),
          ),
          _buildInputBar(context),
        ],
      ),
    );
  }

  // ─── AppBar ───────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(BuildContext context, dynamic chatState) {
    return AppBar(
      backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      elevation: 0,
      centerTitle: false,
      titleSpacing: 0,
      leading: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Container(
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
        ),
      ),
      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PathwayIQ',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
          Text(
            'Your Brilliant Career Sibling 🎯',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondaryLight),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(
            chatState.isMockInterview ? Icons.videocam : Icons.videocam_outlined,
            color: chatState.isMockInterview ? Colors.redAccent : null,
          ),
          tooltip: 'Toggle Mock Interview',
          onPressed: () => ref.read(chatProvider.notifier).toggleMockInterview(),
        ),
        IconButton(
          icon: const Icon(Icons.picture_as_pdf_outlined, size: 22),
          tooltip: 'Export Career Report PDF',
          onPressed: () async {
            final user = ref.read(authStateChangesProvider).value;
            await PdfExportService.generateCareerReport(
              userName: user?.name ?? 'User',
              goal: 'Discovering my path', // We'll update this with real memory later
              messages: chatState.messages,
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.refresh_rounded, size: 22),
          tooltip: 'Restart session',
          onPressed: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Restart Session?'),
                content: const Text('This will clear the chat and restart PathwayIQ from the beginning.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                  TextButton(
                    onPressed: () {
                      ref.read(chatProvider.notifier).clearChat();
                      Navigator.pop(context);
                    },
                    child: const Text('Restart', style: TextStyle(color: AppColors.error)),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildInterviewBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: Colors.redAccent.withValues(alpha: 0.1),
      child: const Row(
        children: [
          Icon(Icons.videocam, color: Colors.redAccent, size: 16),
          SizedBox(width: 8),
          Text(
            'MOCK INTERVIEW MODE ACTIVE',
            style: TextStyle(
              color: Colors.redAccent,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          Spacer(),
          Text(
            'Ask for feedback anytime',
            style: TextStyle(color: Colors.redAccent, fontSize: 10),
          ),
        ],
      ),
    );
  }

  // ─── History Drawer ───────────────────────────────────────────────────────

  Widget _buildHistoryDrawer(BuildContext context, dynamic chatState) {
    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(
                  'Chat History',
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  '${chatState.historicalSessions.length} past sessions',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline, color: AppColors.primary),
            title: const Text('Start New Conversation', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
            onTap: () {
              ref.read(chatProvider.notifier).clearChat();
              Navigator.pop(context);
            },
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: chatState.historicalSessions.length,
              itemBuilder: (context, index) {
                final session = chatState.historicalSessions[index];
                final isSelected = session['id'] == chatState.selectedChatId;
                
                return ListTile(
                  leading: Icon(Icons.chat_bubble_outline, color: isSelected ? AppColors.primary : Colors.grey),
                  title: Text(
                    session['title'] ?? 'Session',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? AppColors.primary : null,
                    ),
                  ),
                  selected: isSelected,
                  selectedTileColor: AppColors.primary.withValues(alpha: 0.1),
                  onTap: () {
                    ref.read(chatProvider.notifier).loadSession(session['id'], session['messages']);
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

  // ─── Message Item ─────────────────────────────────────────────────────────

  Widget _buildMessageItem(BuildContext context, ChatMessage msg) {
    if (msg.isUser) return _buildUserBubble(context, msg);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBotBubble(context, msg),
        // Rich payload widgets
        if (msg.messageType == MessageType.quickReplies && msg.quickReplies != null)
          _buildQuickReplies(msg.quickReplies!),
        if (msg.messageType == MessageType.careerTracks && msg.careerTracks != null)
          _buildCareerTrackCards(context, msg.careerTracks!),
        if (msg.messageType == MessageType.roadmapCard && msg.roadmapMilestones != null)
          _buildRoadmapCard(context, msg.roadmapMilestones!),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildUserBubble(BuildContext context, ChatMessage msg) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(18),
            bottomRight: Radius.circular(4),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          msg.text,
          style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4),
        ),
      ),
    );
  }

  Widget _buildBotBubble(BuildContext context, ChatMessage msg) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bot avatar
          Container(
            width: 30,
            height: 30,
            margin: const EdgeInsets.only(top: 4, right: 8),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
          ),
          Flexible(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: _buildFormattedText(context, msg.text),
            ),
          ),
        ],
      ),
    );
  }

  /// Renders **bold** markdown in bot messages
  Widget _buildFormattedText(BuildContext context, String text) {
    final baseStyle = TextStyle(
      color: Theme.of(context).textTheme.bodyLarge?.color,
      fontSize: 14.5,
      height: 1.55,
    );

    final spans = <TextSpan>[];
    final regex = RegExp(r'\*\*(.+?)\*\*');
    int last = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > last) {
        spans.add(TextSpan(text: text.substring(last, match.start), style: baseStyle));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: baseStyle.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
      ));
      last = match.end;
    }
    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last), style: baseStyle));
    }

    return RichText(text: TextSpan(children: spans.isEmpty ? [TextSpan(text: text, style: baseStyle)] : spans));
  }

  // ─── Quick Replies ────────────────────────────────────────────────────────

  Widget _buildQuickReplies(List<String> replies) {
    return Padding(
      padding: const EdgeInsets.only(left: 46, bottom: 8, top: 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: replies.map((reply) => GestureDetector(
          onTap: () => _sendMessage(reply),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
            ),
            child: Text(
              reply,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        )).toList(),
      ),
    );
  }

  // ─── Career Track Cards ───────────────────────────────────────────────────

  Widget _buildCareerTrackCards(BuildContext context, List<CareerTrack> tracks) {
    return Padding(
      padding: const EdgeInsets.only(left: 46, top: 8, bottom: 8),
      child: SizedBox(
        height: 200,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: tracks.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, i) => _buildTrackCard(context, tracks[i]),
        ),
      ),
    );
  }

  Widget _buildTrackCard(BuildContext context, CareerTrack track) {
    final typeColor = track.trackType == 'common'
        ? AppColors.neonGreen
        : track.trackType == 'emerging'
            ? AppColors.neonCyan
            : AppColors.neonPurple;

    return GestureDetector(
      onTap: () {
        _sendMessage(track.name);
        context.push('/career-insight', extra: track);
      },
      child: Container(
        width: 195,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: typeColor.withValues(alpha: 0.4), width: 1.5),
          boxShadow: [
            BoxShadow(color: typeColor.withValues(alpha: 0.1), blurRadius: 12, spreadRadius: 1),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(track.emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    track.trackType.toUpperCase(),
                    style: TextStyle(fontSize: 9, color: typeColor, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              track.name,
              style: TextStyle(
                color: Theme.of(context).textTheme.titleMedium?.color,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              track.salaryRange,
              style: const TextStyle(color: AppColors.neonGreen, fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary.withValues(alpha: 0.8), AppColors.secondary.withValues(alpha: 0.8)],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Tell me more →',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Roadmap Card ─────────────────────────────────────────────────────────

  Widget _buildRoadmapCard(BuildContext context, List<RoadmapMilestone> milestones) {
    return Padding(
      padding: const EdgeInsets.only(left: 46, top: 8, bottom: 8, right: 8),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.3)),
          ),
          child: ExpansionTile(
            leading: const Icon(Icons.map_outlined, color: AppColors.neonCyan),
            title: const Text(
              '6-Month Roadmap',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            subtitle: Text(
              '${milestones.length} milestones',
              style: const TextStyle(color: AppColors.textSecondaryLight, fontSize: 12),
            ),
            children: milestones.map((m) => _buildMilestoneTile(m)).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildMilestoneTile(RoadmapMilestone milestone) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 5, right: 10),
            decoration: const BoxDecoration(color: AppColors.neonCyan, shape: BoxShape.circle),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  milestone.month,
                  style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(milestone.task, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  '💡 ${milestone.why}',
                  style: const TextStyle(color: AppColors.textSecondaryLight, fontSize: 11, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Typing Indicator ─────────────────────────────────────────────────────

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 46, top: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DotIndicator(delay: 0),
              SizedBox(width: 4),
              _DotIndicator(delay: 200),
              SizedBox(width: 4),
              _DotIndicator(delay: 400),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Input Bar ────────────────────────────────────────────────────────────

  Widget _buildInputBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        border: Border(top: BorderSide(color: Colors.grey.withValues(alpha: 0.15))),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Type a career, subject, or question...',
                  hintStyle: const TextStyle(color: AppColors.textSecondaryLight, fontSize: 14),
                  filled: true,
                  fillColor: Theme.of(context).scaffoldBackgroundColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onSubmitted: (_) => _sendMessage(),
                maxLines: 3,
                minLines: 1,
                textInputAction: TextInputAction.send,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Animated Dot Indicator ───────────────────────────────────────────────────

class _DotIndicator extends StatefulWidget {
  final int delay;
  const _DotIndicator({required this.delay});

  @override
  State<_DotIndicator> createState() => _DotIndicatorState();
}

class _DotIndicatorState extends State<_DotIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _anim = Tween(begin: 0.4, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width: 7,
        height: 7,
        decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
      ),
    );
  }
}
