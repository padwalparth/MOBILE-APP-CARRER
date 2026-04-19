import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/colors.dart';
import '../providers/recommendation_provider.dart';

class QuizHistoryScreen extends ConsumerStatefulWidget {
  const QuizHistoryScreen({super.key});

  @override
  ConsumerState<QuizHistoryScreen> createState() => _QuizHistoryScreenState();
}

class _QuizHistoryScreenState extends ConsumerState<QuizHistoryScreen> {
  final Set<int> _selectedIndices = {};
  bool _isSelectionMode = false;

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(quizHistoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _isSelectionMode ? '${_selectedIndices.length} SELECTED' : 'ANALYSIS HISTORY',
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.white, letterSpacing: 2),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(_isSelectionMode ? Icons.close_rounded : Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () {
            if (_isSelectionMode) {
              setState(() {
                _isSelectionMode = false;
                _selectedIndices.clear();
              });
            } else {
              context.pop();
            }
          },
        ),
      ),
      body: historyAsync.when(
        data: (results) {
          if (results.isEmpty) {
            return _buildEmptyState(context);
          }
          return Stack(
            children: [
              ListView.builder(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 100),
                physics: const BouncingScrollPhysics(),
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final result = results[index];
                  final isSelected = _selectedIndices.contains(index);
                  return _buildHistoryCard(context, ref, result, index, isSelected, results);
                },
              ),
              if (_selectedIndices.length == 2)
                Positioned(
                  bottom: 32,
                  left: 24,
                  right: 24,
                  child: ElevatedButton(
                    onPressed: () {
                      final selectedResults = _selectedIndices.map((i) => results[i]).toList();
                      context.push('/quiz/intro/compare', extra: selectedResults);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 10,
                      shadowColor: AppColors.primary.withOpacity(0.5),
                    ),
                    child: const Text('COMPARE GROWTH', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.5)),
                  ).animate().scale(begin: const Offset(0.8, 0.8)),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, __) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.white54))),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_rounded, color: Colors.white.withOpacity(0.1), size: 100),
          const SizedBox(height: 24),
          const Text(
            'NO HISTORY FOUND',
            style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1),
          ),
          const SizedBox(height: 8),
          const Text(
            'Complete a quiz to see your analysis here.',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => context.push('/quiz/intro'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('TAKE QUIZ', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, WidgetRef ref, dynamic result, int index, bool isSelected, List<dynamic> allResults) {
    final dateFormat = DateFormat('MMM d, yyyy • hh:mm a');
    final topCareer = result.recommendedCareers.isNotEmpty ? result.recommendedCareers.first.name : 'Unknown';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary.withOpacity(0.1) : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isSelected ? AppColors.primary : AppColors.glassBorder),
        boxShadow: isSelected ? [BoxShadow(color: AppColors.primary.withOpacity(0.1), blurRadius: 20)] : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onLongPress: () {
            setState(() {
              _isSelectionMode = true;
              if (_selectedIndices.contains(index)) {
                _selectedIndices.remove(index);
                if (_selectedIndices.isEmpty) _isSelectionMode = false;
              } else {
                if (_selectedIndices.length < 2) _selectedIndices.add(index);
              }
            });
          },
          onTap: () {
            if (_isSelectionMode) {
              setState(() {
                if (_selectedIndices.contains(index)) {
                  _selectedIndices.remove(index);
                  if (_selectedIndices.isEmpty) _isSelectionMode = false;
                } else {
                  if (_selectedIndices.length < 2) _selectedIndices.add(index);
                }
              });
            } else {
              ref.read(quizProvider.notifier).setHistoryResult(result);
              context.push('/quiz/intro/result');
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dateFormat.format(result.timestamp).toUpperCase(),
                      style: TextStyle(color: isSelected ? AppColors.primary : Colors.white38, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1),
                    ),
                    if (_isSelectionMode)
                      Icon(
                        isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                        color: isSelected ? AppColors.primary : Colors.white24,
                        size: 20,
                      )
                    else
                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 14),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  topCareer.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.analytics_rounded, color: isSelected ? AppColors.primary.withOpacity(0.5) : Colors.white24, size: 14),
                    const SizedBox(width: 8),
                    Text(
                      'AI Match Analysis Complete',
                      style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.05);
  }
}
