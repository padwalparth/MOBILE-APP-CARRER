import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/course_entity.dart';
import '../providers/bookmark_provider.dart';
import '../providers/comparison_provider.dart';

class CourseCard extends ConsumerWidget {
  final CourseEntity course;
  final VoidCallback? onTap;

  const CourseCard({super.key, required this.course, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarkedIds = ref.watch(bookmarkedIdsProvider).value ?? [];
    final isBookmarked = bookmarkedIds.contains(course.id);
    final comparisonList = ref.watch(comparisonProvider);
    final isSelectedForComparison = comparisonList.any((c) => c.id == course.id);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelectedForComparison ? AppColors.primary : AppColors.glassBorder,
            width: isSelectedForComparison ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        course.stream.toUpperCase(),
                        style: TextStyle(
                          color: _getStreamColor(course.stream),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        isBookmarked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: isBookmarked ? AppColors.secondary : Colors.white38,
                        size: 24,
                      ),
                      onPressed: () => ref.read(bookmarkProvider.notifier).toggleBookmark(course, isBookmarked),
                    ),
                    Checkbox(
                      value: isSelectedForComparison,
                      onChanged: (_) => ref.read(comparisonProvider.notifier).toggleSelection(course),
                      activeColor: AppColors.primary,
                      checkColor: Colors.black,
                      side: const BorderSide(color: Colors.white24, width: 2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              course.description,
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13, height: 1.5, fontWeight: FontWeight.w500),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.school_rounded, size: 14, color: Colors.white70),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('ELIGIBILITY', style: TextStyle(color: Colors.white38, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                      Text(
                        course.eligibility,
                        style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Text('AVG SALARY', style: TextStyle(color: AppColors.success, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                      const SizedBox(height: 2),
                      Text(
                        course.averageSalary,
                        style: const TextStyle(
                          color: AppColors.success,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStreamColor(String stream) {
    switch (stream.toLowerCase()) {
      case 'science': return AppColors.accent;
      case 'commerce': return AppColors.primary;
      case 'arts': return AppColors.secondary;
      default: return Colors.white38;
    }
  }
}
