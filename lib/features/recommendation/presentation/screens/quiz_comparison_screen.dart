import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/quiz_result.dart';

class QuizComparisonScreen extends StatelessWidget {
  final List<QuizResult> results;

  const QuizComparisonScreen({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    if (results.length < 2) return const SizedBox.shrink();

    // Sort by timestamp to ensure chronological comparison (Old vs New)
    final sortedResults = List<QuizResult>.from(results)..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final oldResult = sortedResults[0];
    final newResult = sortedResults[1];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'GROWTH ANALYSIS',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.white, letterSpacing: 2),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(oldResult, newResult),
            const SizedBox(height: 48),
            const Text(
              'INTEREST PROFILE SHIFT',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 2),
            ),
            const SizedBox(height: 32),
            _buildComparisonChart(oldResult, newResult),
            const SizedBox(height: 48),
            _buildInsightCard(oldResult, newResult),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(QuizResult oldR, QuizResult newR) {
    final df = DateFormat('MMM d');
    return Row(
      children: [
        _buildDateNode(df.format(oldR.timestamp), "BASELINE", Colors.white38),
        const Expanded(child: Divider(color: Colors.white10, indent: 10, endIndent: 10)),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.trending_up_rounded, color: AppColors.primary, size: 24),
        ),
        const Expanded(child: Divider(color: Colors.white10, indent: 10, endIndent: 10)),
        _buildDateNode(df.format(newR.timestamp), "CURRENT", AppColors.primary),
      ],
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildDateNode(String date, String label, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 8, letterSpacing: 1)),
        const SizedBox(height: 4),
        Text(date, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
      ],
    );
  }

  Widget _buildComparisonChart(QuizResult oldR, QuizResult newR) {
    final categories = ['R', 'I', 'A', 'S', 'E', 'C'];
    final categoryNames = {
      'R': 'REALISTIC',
      'I': 'INVESTIGATIVE',
      'A': 'ARTISTIC',
      'S': 'SOCIAL',
      'E': 'ENTERPRISING',
      'C': 'CONVENTIONAL',
    };

    return Column(
      children: categories.map((cat) {
        final score1 = oldR.scores['RIASEC_$cat'] ?? 0;
        final score2 = newR.scores['RIASEC_$cat'] ?? 0;
        final name = categoryNames[cat]!;

        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(name, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 0.5)),
                  _buildTrendIndicator(score1, score2),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 32,
                child: Stack(
                  children: [
                    // Old score bar (Background/Ghost)
                    FractionallySizedBox(
                      widthFactor: (score1 / 10).clamp(0.02, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white10),
                        ),
                      ),
                    ),
                    // New score bar (Foreground)
                    FractionallySizedBox(
                      widthFactor: (score2 / 10).clamp(0.02, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.05);
      }).toList(),
    );
  }

  Widget _buildTrendIndicator(int s1, int s2) {
    final diff = s2 - s1;
    if (diff == 0) return const Text('STABLE', style: TextStyle(color: Colors.white24, fontSize: 9, fontWeight: FontWeight.w900));
    final isUp = diff > 0;
    return Row(
      children: [
        Icon(isUp ? Icons.north_east_rounded : Icons.south_east_rounded, color: isUp ? AppColors.success : AppColors.error, size: 10),
        const SizedBox(width: 4),
        Text(
          '${isUp ? '+' : ''}$diff',
          style: TextStyle(color: isUp ? AppColors.success : AppColors.error, fontSize: 10, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }

  Widget _buildInsightCard(QuizResult oldR, QuizResult newR) {
    // Basic logic to find the biggest shift
    String biggestShiftCat = 'R';
    int maxShift = 0;
    newR.scores.forEach((key, value) {
      if (!key.startsWith('RIASEC_')) return;
      final oldVal = oldR.scores[key] ?? 0;
      final shift = (value - oldVal).abs();
      if (shift > maxShift) {
        maxShift = shift;
        biggestShiftCat = key;
      }
    });

    final catName = {
      'RIASEC_R': 'Realistic (Hands-On) thinking',
      'RIASEC_I': 'Investigative Inquiry',
      'RIASEC_A': 'Artistic Expression',
      'RIASEC_S': 'Social & Empathetic drive',
      'RIASEC_E': 'Entrepreneurial Drive',
      'RIASEC_C': 'Conventional & Organised focus',
    }[biggestShiftCat] ?? 'Professional Focus';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        children: [
          const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 24),
          const SizedBox(height: 16),
          const Text(
            'AI GROWTH INSIGHT',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1),
          ),
          const SizedBox(height: 12),
          Text(
            'Your $catName has shifted significantly since your last analysis. This suggests your professional interests are becoming more clearly defined.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.6),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms).scale(begin: const Offset(0.95, 0.95));
  }
}
