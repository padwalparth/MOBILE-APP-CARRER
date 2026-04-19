import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/exam_entity.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/notification_service.dart';

class ExamDetailScreen extends ConsumerWidget {
  final EntranceExam exam;

  const ExamDetailScreen({super.key, required this.exam});

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      debugPrint('Could not launch $url');
    }
  }

  void _scheduleReminder(BuildContext context) async {
    final now = DateTime.now();
    final targetDate = exam.registrationDeadline ?? exam.date;
    
    // Default reminder 3 days before deadline if possible, otherwise 1 day before, otherwise now
    DateTime reminderDate = targetDate.subtract(const Duration(days: 3));
    if (reminderDate.isBefore(now)) {
      reminderDate = targetDate.subtract(const Duration(days: 1));
    }
    if (reminderDate.isBefore(now)) {
      reminderDate = now.add(const Duration(seconds: 10)); // Test reminder in 10s if already passed
    }

    await NotificationService().scheduleExamReminder(
      id: exam.id.hashCode,
      title: 'Exam Reminder: ${exam.name}',
      body: 'Register before the deadline on ${targetDate.day}/${targetDate.month}!',
      scheduledDate: reminderDate,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Reminder set for ${reminderDate.day}/${reminderDate.month}'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormatted = "${exam.date.day}/${exam.date.month}/${exam.date.year}";
    final deadlineFormatted = exam.registrationDeadline != null 
        ? "${exam.registrationDeadline!.day}/${exam.registrationDeadline!.month}/${exam.registrationDeadline!.year}" 
        : "Not specified";

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'EXAM OVERVIEW',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 2, color: AppColors.primary),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined, color: AppColors.primary),
            onPressed: () => _scheduleReminder(context),
            tooltip: 'Set Reminder',
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: AppColors.glassBorder),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.05),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    exam.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                    ),
                    child: Text(
                      exam.category.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
            
            const SizedBox(height: 48),
            
            // Key Info Section
            Row(
              children: [
                Expanded(child: _buildSmallInfoCard(context, Icons.calendar_today_rounded, 'EXAM DATE', dateFormatted)),
                const SizedBox(width: 16),
                Expanded(child: _buildSmallInfoCard(context, Icons.timer_outlined, 'DEADLINE', deadlineFormatted)),
              ],
            ),
            
            const SizedBox(height: 32),
            _buildInfoRow(context, Icons.info_outline_rounded, 'ABOUT EXAM', exam.description),
            
            if (exam.eligibilityCriteria != null || exam.minPercentage != null) ...[
              const SizedBox(height: 32),
              _buildEligibilitySection(context),
            ],

            if (exam.syllabus != null) ...[
              const SizedBox(height: 32),
              _buildInfoRow(context, Icons.menu_book_rounded, 'SYLLABUS', exam.syllabus!),
            ],

            if (exam.applicationFee != null) ...[
              const SizedBox(height: 32),
              _buildInfoRow(context, Icons.payments_outlined, 'APPLICATION FEE', exam.applicationFee!),
            ],

            const SizedBox(height: 48),
            
            // Actions Section
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    context: context,
                    label: 'AM I ELIGIBLE?',
                    icon: Icons.fact_check_rounded,
                    onPressed: () => context.push('/exams/eligibility', extra: exam),
                    isGradient: false,
                  ),
                ),
                if (exam.mockTestLink != null) ...[
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildActionButton(
                      context: context,
                      label: 'MOCK TEST',
                      icon: Icons.quiz_rounded,
                      onPressed: () => _launchUrl(exam.mockTestLink!),
                      isGradient: false,
                    ),
                  ),
                ],
              ],
            ),
            
            const SizedBox(height: 16),
            
            _buildActionButton(
              context: context,
              label: 'VISIT OFFICIAL WEBSITE',
              icon: Icons.open_in_new_rounded,
              onPressed: () => _launchUrl(exam.websiteUrl),
              isGradient: true,
            ),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallInfoCard(BuildContext context, IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildEligibilitySection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.verified_user_rounded, color: AppColors.primary, size: 20),
              SizedBox(width: 12),
              Text('ELIGIBILITY CRITERIA', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1)),
            ],
          ),
          const SizedBox(height: 16),
          if (exam.minPercentage != null)
            Text('Minimum Percentage: ${exam.minPercentage}%', style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
          if (exam.requiredSubjects != null) ...[
            const SizedBox(height: 8),
            Text('Required Subjects: ${exam.requiredSubjects!.join(", ")}', style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    required bool isGradient,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
      ),
      child: Ink(
        decoration: BoxDecoration(
          gradient: isGradient ? AppColors.primaryGradient : null,
          color: isGradient ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: isGradient ? null : Border.all(color: AppColors.glassBorder),
          boxShadow: isGradient ? [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ] : null,
        ),
        child: Container(
          height: 60,
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 1)),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 15,
                  height: 1.6,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn().slideX(begin: 0.05);
  }
}
