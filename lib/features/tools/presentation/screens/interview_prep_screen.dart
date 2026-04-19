import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/colors.dart';
import '../providers/interview_provider.dart';

class InterviewPrepScreen extends ConsumerStatefulWidget {
  const InterviewPrepScreen({super.key});

  @override
  ConsumerState<InterviewPrepScreen> createState() => _InterviewPrepScreenState();
}

class _InterviewPrepScreenState extends ConsumerState<InterviewPrepScreen> {
  final _roleController = TextEditingController();
  final _answerController = TextEditingController();

  @override
  void dispose() {
    _roleController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(interviewProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Mock Interview AI',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () {
            ref.read(interviewProvider.notifier).reset();
            context.pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.targetRole == null) ...[
              _buildSetupView(),
            ] else if (state.isCompleted) ...[
              _buildSummaryView(state),
            ] else ...[
              _buildInterviewView(state),
            ],
            if (state.error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  state.error!,
                  style: const TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSetupView() {
    return Column(
      children: [
        const Icon(Icons.record_voice_over_rounded, size: 80, color: AppColors.primary)
            .animate(onPlay: (controller) => controller.repeat())
            .shimmer(duration: 2.seconds),
        const SizedBox(height: 32),
        const Text(
          'Prepare for your dream job with AI-powered mock interviews.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: Colors.white70, height: 1.5),
        ),
        const SizedBox(height: 48),
        _buildTextField(
          controller: _roleController,
          label: 'TARGET CAREER / ROLE',
          hint: 'e.g. Flight Attendant, Software Engineer...',
          icon: Icons.work_outline_rounded,
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: () => ref.read(interviewProvider.notifier).startInterview(_roleController.text),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.black,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: ref.watch(interviewProvider).isLoading
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.black))
              : const Text('START INTERVIEW', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
      ],
    );
  }

  Widget _buildInterviewView(InterviewState state) {
    final currentQ = state.questions[state.currentQuestionIndex];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'QUESTION ${state.currentQuestionIndex + 1}/${state.questions.length}',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: AppColors.primary, letterSpacing: 2),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                state.targetRole!.toUpperCase(),
                style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          currentQ.question,
          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.4),
        ).animate().fadeIn().slideX(begin: 0.05),
        const SizedBox(height: 20),
        
        // How to Answer Guide
        if (currentQ.guide != null) ...[
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: AppColors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  title: Row(
                    children: [
                      const Icon(Icons.lightbulb_outline_rounded, color: AppColors.primary),
                      const SizedBox(width: 12),
                      const Text(
                        'HOW TO ANSWER',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1),
                      ),
                    ],
                  ),
                  content: Text(
                    currentQ.guide!,
                    style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14, height: 1.5),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('GOT IT', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.help_outline_rounded, color: AppColors.primary, size: 16),
                  SizedBox(width: 8),
                  Text(
                    'HOW TO ANSWER?',
                    style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 300.ms),
        ],
        
        const SizedBox(height: 40),
        const Text(
          'YOUR ANSWER',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.white38, letterSpacing: 2),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(
            children: [
              TextField(
                controller: _answerController,
                maxLines: 8,
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black, 
                  fontSize: 16
                ),
                decoration: InputDecoration(
                  hintText: 'Type or speak your response...',
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(20),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.mic_none_rounded, color: AppColors.primary),
                      onPressed: () {
                        // Basic STT integration would go here
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Voice recording coming soon in next update!')),
                        );
                      },
                    ),
                    const Text('TAP TO SPEAK', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: state.isLoading 
            ? null 
            : () async {
                await ref.read(interviewProvider.notifier).submitAnswer(_answerController.text);
                _answerController.clear();
              },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.black,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: state.isLoading
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.black))
              : Text(
                  state.currentQuestionIndex == state.questions.length - 1 ? 'FINISH & SCORE' : 'NEXT QUESTION',
                  style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1),
                ),
        ),
      ],
    );
  }

  Widget _buildSummaryView(InterviewState state) {
    final questions = state.questions;
    final avgScore = questions.isEmpty 
        ? 0.0 
        : questions.fold<int>(0, (sum, q) => sum + (q.score ?? 0)) / questions.length;
    final feedbackColor = avgScore >= 7 ? AppColors.success : AppColors.accent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 2),
            boxShadow: [
              BoxShadow(color: AppColors.primary.withValues(alpha: 0.1), blurRadius: 40, offset: const Offset(0, 20)),
            ],
          ),
          child: Column(
            children: [
              const Text(
                'PERFORMANCE REPORT',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10, color: AppColors.primary, letterSpacing: 3),
              ),
              const SizedBox(height: 24),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 100,
                    width: 100,
                    child: CircularProgressIndicator(
                      value: avgScore / 10,
                      strokeWidth: 10,
                      backgroundColor: Colors.white10,
                      color: feedbackColor,
                    ),
                  ),
                  Text(
                    '${avgScore.toStringAsFixed(1)}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 28),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                avgScore >= 7 ? 'EXCELLENT PREPARATION' : 'ROOM FOR IMPROVEMENT',
                style: TextStyle(color: feedbackColor, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1),
              ),
              const SizedBox(height: 12),
              Text(
                'You have completed the mock interview for ${state.targetRole}. Your average score is ${avgScore.toStringAsFixed(1)}/10.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13, height: 1.5),
              ),
            ],
          ),
        ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
        const SizedBox(height: 40),
        const Text(
          'DETAILED FEEDBACK',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: AppColors.primary, letterSpacing: 2),
        ),
        const SizedBox(height: 20),
        ...state.questions.map((q) => _buildQuestionFeedbackCard(q)),
        const SizedBox(height: 32),
        OutlinedButton(
          onPressed: () => ref.read(interviewProvider.notifier).reset(),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary, width: 2),
            minimumSize: const Size(double.infinity, 64),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
          child: const Text('START NEW SESSION', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, letterSpacing: 1)),
        ),
      ],
    );
  }

  Widget _buildQuestionFeedbackCard(InterviewQuestion q) {
    final scoreColor = (q.score ?? 0) >= 7 ? AppColors.success : AppColors.accent;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  q.question,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: scoreColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: scoreColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '${q.score}/10',
                  style: TextStyle(color: scoreColor, fontWeight: FontWeight.w900, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'FEEDBACK',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 9, color: Colors.white38, letterSpacing: 1.5),
          ),
          const SizedBox(height: 6),
          Text(
            q.feedback ?? 'No feedback given.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13, height: 1.5),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required String hint, required IconData icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.white38, letterSpacing: 1.5),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: TextField(
            controller: controller,
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black, 
              fontSize: 15
            ),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
              prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(20),
            ),
          ),
        ),
      ],
    );
  }
}
