import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/colors.dart';
import '../providers/voice_feedback_provider.dart';

class VoiceFeedbackScreen extends ConsumerStatefulWidget {
  const VoiceFeedbackScreen({super.key});

  @override
  ConsumerState<VoiceFeedbackScreen> createState() => _VoiceFeedbackScreenState();
}

class _VoiceFeedbackScreenState extends ConsumerState<VoiceFeedbackScreen> {

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(voiceFeedbackProvider);
    final notifier = ref.read(voiceFeedbackProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('Voice Coach 🎙️', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (state.transcript.isNotEmpty || state.feedback != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Reset Session',
              onPressed: () => notifier.resetSession(),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header description
              const Text(
                'Improve your communication skills.',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, height: 1.2),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Record your answer to an interview question, presentation intro, or just talk. AI will analyze your clarity and pacing.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // Mic Button Area
              Center(
                child: GestureDetector(
                  onTap: () {
                    if (state.isRecording) {
                      notifier.stopRecording(autoSubmit: true);
                    } else if (!state.isProcessing && state.feedback == null) {
                      notifier.startRecording();
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: state.isRecording ? 120 : 100,
                    width: state.isRecording ? 120 : 100,
                    decoration: BoxDecoration(
                      color: state.isRecording ? Colors.redAccent : AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (state.isRecording ? Colors.redAccent : AppColors.primary).withValues(alpha: 0.3),
                          blurRadius: state.isRecording ? 30 : 15,
                          spreadRadius: state.isRecording ? 10 : 5,
                        )
                      ],
                    ),
                    child: Icon(
                      state.isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                      color: Colors.white,
                      size: state.isRecording ? 48 : 40,
                    ),
                  )
                  .animate(target: state.isRecording ? 1 : 0)
                  .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: const Duration(milliseconds: 800), curve: Curves.easeInOutSine)
                  .then(delay: const Duration(milliseconds: 800))
                  .scale(begin: const Offset(1.1, 1.1), end: const Offset(1, 1), duration: const Duration(milliseconds: 800), curve: Curves.easeInOutSine),
                ),
              ),
              const SizedBox(height: 24),
              
              // Status Text
              Center(
                child: Text(
                  state.isRecording
                      ? 'Listening... Tap to stop & analyze'
                      : state.isProcessing
                          ? 'AI is analyzing your speech... 🤖'
                          : state.feedback != null
                              ? 'Analysis Complete'
                              : 'Tap mic to start recording',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: state.isRecording || state.isProcessing ? FontWeight.bold : FontWeight.normal,
                    color: state.isRecording ? Colors.redAccent : AppColors.primary,
                  ),
                ),
              ).animate(target: state.isRecording ? 1 : 0).fade(duration: const Duration(milliseconds: 300)),

              if (state.error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.redAccent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                  child: Text(state.error!, style: const TextStyle(color: Colors.redAccent), textAlign: TextAlign.center),
                ),
              ],

              // Live Transcript Map
              if (state.transcript.isNotEmpty && state.feedback == null) ...[
                const SizedBox(height: 32),
                const Text('Live Transcript:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
                  child: Text(
                     state.transcript,
                     style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ),
              ],

              // Feedback Result Card
              if (state.feedback != null) ...[
                const SizedBox(height: 32),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.05),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.analytics_outlined, color: AppColors.primary),
                            const SizedBox(width: 8),
                            const Text('AI Feedback', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                            const Spacer(),
                            // Hear Feedback Button (TTS)
                            TextButton.icon(
                              onPressed: () => notifier.speakFeedback(),
                              icon: Icon(state.isSpeaking ? Icons.stop_circle_rounded : Icons.volume_up_rounded, size: 20),
                              label: Text(state.isSpeaking ? 'Stop' : 'Listen'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: _parseMarkdown(state.feedback!),
                      ),
                    ],
                  ),
                ).animate().fade(duration: const Duration(milliseconds: 500)).slideY(begin: 0.2, curve: Curves.easeOutQuad),
                
                const SizedBox(height: 16),
                
                // Show Original Transcript Expander
                Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    title: const Text('Show Original Transcript', style: TextStyle(fontSize: 14, color: Colors.grey)),
                    childrenPadding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
                    iconColor: Colors.grey,
                    collapsedIconColor: Colors.grey,
                    children: [
                      Text(state.transcript, style: const TextStyle(color: Colors.black87, height: 1.5)),
                    ],
                  ),
                ),
              ],
            ],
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
            spans.add(TextSpan(text: match.group(1), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)));
            lastIndex = match.end;
        }
        if (lastIndex < line.length) {
            spans.add(TextSpan(text: line.substring(lastIndex)));
        }
        spans.add(const TextSpan(text: '\n'));
    }
    return RichText(text: TextSpan(style: const TextStyle(color: Color(0xFF333333), fontSize: 15, height: 1.6), children: spans));
  }
}
