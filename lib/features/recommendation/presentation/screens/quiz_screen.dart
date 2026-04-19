import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/colors.dart';
import '../providers/recommendation_provider.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(quizProvider.notifier).loadQuestions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizProvider);

    ref.listen(quizProvider, (previous, next) {
      if (next.result != null && !next.isLoading) {
        context.go('/quiz/intro/result');
      }
    });

    if (quizState.isLoading && quizState.questions.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 50),
              ).animate(onPlay: (controller) => controller.repeat())
               .shimmer(duration: 2.seconds, color: Colors.white24)
               .scale(duration: 1.seconds, begin: const Offset(0.9, 0.9)),
              const SizedBox(height: 32),
              const Text(
                'PERSONALIZING YOUR ANALYSIS',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 2),
              ).animate().fadeIn(delay: 500.ms),
              const SizedBox(height: 12),
              const Text(
                'AI is generating scenario-based questions\ntailored to your interests...',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 12, height: 1.5, fontWeight: FontWeight.w500),
              ).animate().fadeIn(delay: 800.ms),
              const SizedBox(height: 48),
              const CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
            ],
          ),
        ),
      );
    }

    if (quizState.questions.isEmpty) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: Text('NO QUESTIONS FOUND.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1))),
      );
    }

    final currentQuestion = quizState.questions[quizState.currentQuestionIndex];
    final progress = (quizState.currentQuestionIndex + 1) / quizState.questions.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              'QUESTION ${quizState.currentQuestionIndex + 1}/${quizState.questions.length}',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 2, color: Colors.white),
            ),
            const Text('CAREER PSYCHOMETRIC', style: TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
          ],
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => context.go('/index-one'),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress Bar
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ).animate().scaleX(begin: 0, duration: 400.ms),
              ),
              const SizedBox(height: 48),
              
              // Question Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.glassBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Text(
                  currentQuestion.text.toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    color: Colors.white,
                    height: 1.3,
                    letterSpacing: -0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ).animate(key: ValueKey(quizState.currentQuestionIndex)).fadeIn().slideX(begin: 0.1),
              
              const SizedBox(height: 48),

              // Options
              ...currentQuestion.options.asMap().entries.map((entry) {
                final idx = entry.key;
                final text = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: ElevatedButton(
                    onPressed: () {
                      final score = idx + 1; 
                      ref.read(quizProvider.notifier).answerQuestion(currentQuestion.category, score);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: AppColors.glassBorder),
                      ),
                    ),
                    child: Text(
                      text.toUpperCase(),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1),
                    ),
                  ),
                );
              }).toList().animate(interval: 50.ms).fadeIn().slideX(begin: -0.1),
            ],
          ),
        ),
      ),
    );
  }
}
