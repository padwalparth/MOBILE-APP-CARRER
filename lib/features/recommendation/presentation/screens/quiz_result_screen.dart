import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../providers/recommendation_provider.dart';

class QuizResultScreen extends ConsumerWidget {
  const QuizResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizState = ref.watch(quizProvider);
    final result = quizState.result;
    final theme = Theme.of(context);

    if (result == null) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: Center(child: Text('Analysis could not be completed.', style: TextStyle(color: theme.colorScheme.error))),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Your Career Analysis',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.go('/index-one'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Recommendations Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.stars, color: Colors.white, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'Top Recommendations',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  if (result.recommendedCareers.isNotEmpty)
                    ...result.recommendedCareers.take(3).map((career) => Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Chip(
                            label: Text(career, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            side: BorderSide.none,
                          ),
                        ))
                  else
                    const Text('No clear match found. Explore General fields.', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // Score Breakdown
            Text(
              'Your Interest Profile (RIASEC)',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...result.scores.entries.map((entry) {
              final val = entry.value;
              final max = 10; // Assuming 2 questions per category with max score 5 each
              final percent = val / max;
              
              String label = entry.key.replaceFirst('RIASEC_', '');
              String name = _getCategoryName(label);

              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('$name ($label)', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondaryLight)),
                        Text('$val/$max', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: percent,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(_getCategoryColor(label)),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 32),
            OutlinedButton(
              onPressed: () {
                ref.refresh(quizProvider); // Reset quiz
                context.go('/quiz/intro');
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Retake Quiz', style: TextStyle(color: AppColors.primary, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  String _getCategoryName(String code) {
    switch (code) {
      case 'R': return 'Realistic';
      case 'I': return 'Investigative';
      case 'A': return 'Artistic';
      case 'S': return 'Social';
      case 'E': return 'Enterprising';
      case 'C': return 'Conventional';
      default: return code;
    }
  }

  Color _getCategoryColor(String code) {
    switch (code) {
      case 'R': return Colors.redAccent; // Doer
      case 'I': return Colors.blueAccent; // Thinker
      case 'A': return Colors.orangeAccent; // Creator
      case 'S': return Colors.greenAccent; // Helper
      case 'E': return Colors.purpleAccent; // Persuader
      case 'C': return Colors.tealAccent; // Organizer
      default: return Colors.grey;
    }
  }
}
