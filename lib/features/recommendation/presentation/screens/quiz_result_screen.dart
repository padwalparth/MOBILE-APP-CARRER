import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/colors.dart';
import '../providers/recommendation_provider.dart';
import '../../domain/entities/recommendation_signal.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class QuizResultScreen extends ConsumerStatefulWidget {
  const QuizResultScreen({super.key});

  @override
  ConsumerState<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends ConsumerState<QuizResultScreen> {
  final GlobalKey _shareKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizProvider);
    final result = quizState.result;

    if (result == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: Text('ANALYSIS FAILED.', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w900, letterSpacing: 1))),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'CAREER INTELLIGENCE',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.white, letterSpacing: 2),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => context.go('/index-one'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded, color: AppColors.primary, size: 20),
            onPressed: () => _shareResult(result),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // HERO CARD: TOP RECOMMENDATIONS
            RepaintBoundary(
              key: _shareKey,
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 30, offset: const Offset(0, 15)),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 40),
                    const SizedBox(height: 16),
                    const Text(
                      'AI RECOMMENDATIONS',
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                    ),
                    const SizedBox(height: 24),
                    ...result.recommendedCareers.map((recommendation) => _buildCareerRankItem(recommendation)).toList(),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1),
            
            const SizedBox(height: 40),

            // SIMULATION MODE
            _buildSimulationSection(ref, result.scores),
            
            const SizedBox(height: 40),
            
            // INTEREST PROFILE (RIASEC)
            const Text(
              'INTEREST PROFILE BREAKDOWN',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: AppColors.primary, letterSpacing: 2),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 24),
            
            ...result.scores.entries.map((entry) {
              final val = entry.value;
              final max = 50; 
              final percent = (val / max).clamp(0.0, 1.0);
              String label = entry.key.replaceFirst('RIASEC_', '');
              String name = _getCategoryName(label);
              Color catColor = _getCategoryColor(label);

              return _buildInterestBar(name, val, max, percent, catColor);
            }).toList().animate(interval: 50.ms).fadeIn(delay: 300.ms).slideX(begin: 0.1),

            const SizedBox(height: 40),
            
            OutlinedButton(
              onPressed: () {
                ref.refresh(quizProvider); 
                context.go('/quiz/intro');
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.glassBorder),
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                backgroundColor: AppColors.surface,
              ),
              child: const Text('RESET & RETAKE QUIZ', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
            ).animate().fadeIn(delay: 600.ms),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildCareerRankItem(dynamic career) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  career.name.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
                ),
              ),
              Text(
                '${(career.confidenceScore * 100).toInt()}%',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Rank progress bar
          Container(
            height: 6,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: career.confidenceScore,
              child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10))),
            ),
          ),
          const SizedBox(height: 12),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              title: const Text('Why did I get this?', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(top: 8),
              iconColor: Colors.white,
              collapsedIconColor: Colors.white,
              children: [
                if (career.insights.isNotEmpty) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: career.insights.map<Widget>((insight) => Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                        ),
                        child: Text(
                          insight,
                          style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w800),
                        ),
                      )).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  career.explanation,
                  style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.5, fontWeight: FontWeight.w500),
                ),
                if (career.counterfactual != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.psychology_outlined, color: AppColors.accent, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            career.counterfactual!,
                            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11, fontStyle: FontStyle.italic, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text('HELPFUL?', style: TextStyle(color: Colors.white38, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(width: 12),
                    _buildFeedbackIcon(Icons.thumb_up_rounded, true, career.name),
                    const SizedBox(width: 8),
                    _buildFeedbackIcon(Icons.thumb_down_rounded, false, career.name),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackIcon(IconData icon, bool isHelpful, String careerName) {
    return InkWell(
      onTap: () async {
        final authState = ref.read(authStateChangesProvider).value;
        if (authState == null) return;
        
        final feedback = RecommendationFeedback(
          userId: authState.id,
          recommendationName: careerName,
          isHelpful: isHelpful,
          timestamp: DateTime.now(),
        );
        
        await ref.read(feedbackRepositoryProvider).sendFeedback(feedback);
        
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(
               content: Text(isHelpful ? 'Thanks for the feedback! 🚀' : 'Got it! We will refine your results.'),
               duration: const Duration(seconds: 1),
               backgroundColor: isHelpful ? AppColors.success : AppColors.error,
             ),
           );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 14, color: Colors.white54),
      ),
    );
  }

  Widget _buildSimulationSection(WidgetRef ref, Map<String, int> scores) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.tune_rounded, color: AppColors.primary, size: 20),
              SizedBox(width: 12),
              Text('SIMULATION MODE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Adjust your scores to see how recommendations change.',
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
          const SizedBox(height: 24),
          ...scores.entries.map((entry) {
            final label = entry.key.replaceFirst('RIASEC_', '');
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(width: 20, child: Text(label, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w900, fontSize: 12))),
                  Expanded(
                    child: Slider(
                      value: entry.value.toDouble().clamp(0.0, 50.0),
                      min: 0,
                      max: 50,
                      divisions: 50,
                      activeColor: _getCategoryColor(label),
                      onChanged: (val) {
                        final newScores = Map<String, int>.from(scores);
                        newScores[entry.key] = val.toInt();
                        ref.read(quizProvider.notifier).reRunSimulation(newScores);
                      },
                    ),
                  ),
                  Text('${entry.value}', style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ),
            );
          }).toList(),
          const SizedBox(height: 12),
          const Center(
            child: Text('AI RE-ANALYZES INSTANTLY', style: TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestBar(String name, int val, int max, double percent, Color catColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1)),
              Text('$val/$max', style: TextStyle(color: catColor, fontWeight: FontWeight.w900, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 4,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(10)),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percent,
              child: Container(
                decoration: BoxDecoration(
                  color: catColor,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [BoxShadow(color: catColor.withOpacity(0.2), blurRadius: 4)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _shareResult(dynamic result) async {
    try {
      // 1. Capture the widget
      final boundary = _shareKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      
      // Let it settle for a frame if needed (not usually needed in button callback)
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      // 2. Save to temp directory
      final directory = await getTemporaryDirectory();
      final imagePath = '${directory.path}/career_analysis_${DateTime.now().millisecondsSinceEpoch}.png';
      final imageFile = File(imagePath);
      await imageFile.writeAsBytes(pngBytes);

      // 3. Share
      final careers = result.recommendedCareers.map((c) => c.name).join(', ');
      await Share.shareXFiles(
        [XFile(imagePath)],
        text: "I just found my perfect career paths: $careers! Discover yours too at AI Career Guide.",
      );
    } catch (e) {
      debugPrint('Share failed: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to generate sharing card.')),
      );
    }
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
      case 'R': return const Color(0xFFFF5252);
      case 'I': return const Color(0xFF448AFF);
      case 'A': return const Color(0xFFFFAB40);
      case 'S': return const Color(0xFF69F0AE);
      case 'E': return const Color(0xFFE040FB);
      case 'C': return const Color(0xFF18FFFF);
      default: return Colors.grey;
    }
  }
}
