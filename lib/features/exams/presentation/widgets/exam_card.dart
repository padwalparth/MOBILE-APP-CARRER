import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/exam_entity.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ExamCard extends ConsumerWidget {
  final EntranceExam exam;
  final VoidCallback? onTap;

  const ExamCard({super.key, required this.exam, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authStateChangesProvider);
    final userInterest = userAsync.maybeWhen(
      data: (user) => user?.interestField,
      orElse: () => null,
    );

    final isMatched = userInterest != null && 
        exam.category.toLowerCase().contains(userInterest.toLowerCase());

    final dateFormatted = "${exam.date.day}/${exam.date.month}/${exam.date.year}";
    
    // Countdown logic
    final now = DateTime.now();
    final targetDate = exam.registrationDeadline ?? exam.date;
    final difference = targetDate.difference(now);
    final daysLeft = difference.inDays;
    
    String countdownText = "";
    Color countdownColor = Colors.white38;
    if (daysLeft > 0) {
      if (daysLeft < 7) {
        countdownText = "$daysLeft DAYS LEFT TO REGISTER";
        countdownColor = Colors.orangeAccent;
      } else {
        countdownText = "$daysLeft DAYS LEFT";
      }
    } else if (daysLeft == 0) {
      if (difference.inHours > 0) {
        countdownText = "${difference.inHours} HOURS LEFT";
        countdownColor = Colors.redAccent;
      } else {
        countdownText = "CLOSING SOON";
        countdownColor = Colors.redAccent;
      }
    } else {
      countdownText = "REGISTRATION CLOSED";
      countdownColor = Colors.white24;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isMatched ? AppColors.primary.withOpacity(0.5) : AppColors.glassBorder),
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
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                      ),
                      child: Text(
                        exam.category.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    if (isMatched) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'MATCHED FOR YOU',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  dateFormatted,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              exam.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              exam.description,
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 13,
                height: 1.5,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text(
                      'EXAM DETAILS',
                      style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.primary),
                  ],
                ),
                if (countdownText.isNotEmpty)
                  Text(
                    countdownText,
                    style: TextStyle(
                      color: countdownColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ).animate().fadeIn().slideX(begin: 0.1),
    );
  }
}
