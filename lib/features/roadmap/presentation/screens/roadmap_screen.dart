import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:ai_career_guide/core/theme/colors.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';
import 'package:ai_career_guide/features/roadmap/presentation/providers/roadmap_provider.dart';
import 'package:ai_career_guide/features/roadmap/presentation/widgets/gamification_bar_widget.dart';
import 'package:ai_career_guide/features/roadmap/presentation/widgets/peer_banner_widget.dart';
import 'package:ai_career_guide/features/roadmap/presentation/widgets/milestone_card_widget.dart';
import 'package:ai_career_guide/features/roadmap/presentation/widgets/badge_earned_dialog.dart';

class RoadmapScreen extends ConsumerStatefulWidget {
  const RoadmapScreen({super.key});

  @override
  ConsumerState<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends ConsumerState<RoadmapScreen> {
  @override
  Widget build(BuildContext context) {
    final roadmapState = ref.watch(roadmapProvider);
    final milestones = roadmapState.milestones;
    final user = ref.watch(authStateChangesProvider).value;

    // Listen for badge celebrations and general messages
    ref.listen<RoadmapState>(roadmapProvider, (prev, next) {
      // 1. Badge Celebration
      if (next.newlyEarnedBadgeId != null &&
          (prev?.newlyEarnedBadgeId != next.newlyEarnedBadgeId)) {
        final badge = next.gamification.badges
            .where((b) => b.id == next.newlyEarnedBadgeId)
            .firstOrNull;
        if (badge != null && mounted) {
          BadgeEarnedDialog.show(context, badge);
          ref.read(roadmapProvider.notifier).clearNewBadge();
        }
      }

      // 2. Success Messages (Toasts)
      if (next.message != null && prev?.message != next.message) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              next.message!,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 2),
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          ),
        );
        ref.read(roadmapProvider.notifier).clearMessage();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: roadmapState.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : milestones.isEmpty
              ? _buildEmptyState(context)
              : CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // ─── App Bar ───────────────────────────
                    SliverAppBar(
                      pinned: true,
                      backgroundColor: AppColors.background,
                      elevation: 0,
                      centerTitle: true,
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white, size: 20),
                        onPressed: () => context.pop(),
                      ),
                      title: Text(
                        roadmapState.careerPath ?? 'Career Roadmap',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          letterSpacing: -0.5,
                          color: Colors.white,
                        ),
                      ),
                      actions: [
                        if (roadmapState.gamification.earnedBadgeCount > 0)
                          IconButton(
                            icon: const Icon(Icons.emoji_events_rounded,
                                color: AppColors.primary, size: 22),
                            onPressed: () => _showBadgesSheet(context, roadmapState),
                          ),
                      ],
                    ),

                    // ─── Grade Pill ───────────────────────
                    if (roadmapState.userGrade != null &&
                        roadmapState.userGrade!.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Center(
                          child: Container(
                            margin: const EdgeInsets.only(top: 4, bottom: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.school_rounded,
                                    color: AppColors.accent, size: 14),
                                const SizedBox(width: 6),
                                Text(
                                  _formatGradeLabel(roadmapState.userGrade!),
                                  style: const TextStyle(
                                    color: AppColors.accent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(duration: 300.ms),
                        ),
                      ),

                    // ─── Gamification Bar ─────────────────
                    SliverToBoxAdapter(
                      child: GamificationBarWidget(
                        gamification: roadmapState.gamification,
                        overallProgress: roadmapState.overallProgress,
                      ),
                    ),

                    // ─── Peer Banner ──────────────────────
                    SliverToBoxAdapter(
                      child: PeerBannerWidget(
                        peerCount: roadmapState.peerCount,
                        careerPath: roadmapState.careerPath ?? '',
                        city: user?.city,
                      ),
                    ),

                    // ─── Milestone List ───────────────────
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final item = milestones[index];
                            return MilestoneCardWidget(
                              milestone: item,
                              effectiveStatus:
                                  roadmapState.effectiveStatus(item),
                              effectiveProgress:
                                  roadmapState.effectiveProgress(item),
                              isLast: index == milestones.length - 1,
                              index: index,
                              onToggleComplete: () {
                                ref
                                    .read(roadmapProvider.notifier)
                                    .toggleMilestoneComplete(item.id);
                              },
                              onProgressChanged: (value) {
                                ref
                                    .read(roadmapProvider.notifier)
                                    .updateMilestoneProgress(item.id, value);
                              },
                            );
                          },
                          childCount: milestones.length,
                        ),
                      ),
                    ),

                    // Bottom spacing
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 40),
                    ),
                  ],
                ),
    );
  }

  String _formatGradeLabel(String grade) {
    final digits = RegExp(r'\d+').firstMatch(grade.trim())?.group(0);
    if (digits == null) return 'Grade $grade Timeline';
    final num = int.tryParse(digits) ?? 0;
    if (num <= 10) return 'Grade 9–10 Timeline';
    return 'Grade 11–12 Timeline';
  }

  void _showBadgesSheet(BuildContext context, RoadmapState roadmapState) {
    final badges = roadmapState.gamification.badges;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Your Badges',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${roadmapState.gamification.earnedBadgeCount} of ${badges.length} earned',
                style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 200,
                child: badges.isEmpty
                    ? const Center(
                        child: Text(
                          'Complete milestones to earn badges!',
                          style: TextStyle(color: Colors.white38, fontSize: 14),
                        ),
                      )
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: badges.length,
                        separatorBuilder: (context, index) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final b = badges[index];
                          return Container(
                            width: 140,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: b.isEarned
                                  ? AppColors.primary.withValues(alpha: 0.08)
                                  : Colors.white.withValues(alpha: 0.03),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: b.isEarned
                                    ? AppColors.primary.withValues(alpha: 0.3)
                                    : Colors.white10,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.workspace_premium_rounded,
                                  color: b.isEarned
                                      ? AppColors.primary
                                      : Colors.white24,
                                  size: 36,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  b.name,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: b.isEarned
                                        ? Colors.white
                                        : Colors.white30,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                if (b.isEarned)
                                  const Text(
                                    '✓ Earned',
                                    style: TextStyle(
                                      color: AppColors.success,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  )
                                else
                                  const Text(
                                    'Locked',
                                    style: TextStyle(
                                      color: Colors.white24,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                          ).animate().fadeIn(delay: (index * 80).ms);
                        },
                      ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: const Icon(Icons.map_rounded,
                  size: 64, color: AppColors.primary),
            ),
            const SizedBox(height: 32),
            const Text(
              'Ready to build your path?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Generate a personalized 6-month career roadmap by completing our quick assessment.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  height: 1.5),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => context.go('/quiz/intro'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
              child: const Text('Start Assessment',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 16)),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9));
  }
}
