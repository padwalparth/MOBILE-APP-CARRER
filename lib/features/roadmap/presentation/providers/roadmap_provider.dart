import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';
import 'package:ai_career_guide/features/roadmap/domain/entities/milestone.dart';
import 'package:ai_career_guide/features/roadmap/domain/entities/gamification_entity.dart';
import 'package:ai_career_guide/features/roadmap/domain/entities/badge_entity.dart';
import 'package:ai_career_guide/features/roadmap/domain/repositories/roadmap_repository.dart';
import 'package:ai_career_guide/features/roadmap/data/repositories/roadmap_repository_impl.dart';
import 'package:ai_career_guide/features/roadmap/data/sources/roadmap_data_source.dart';
import 'package:ai_career_guide/features/roadmap/data/sources/roadmap_firestore_source.dart';
import 'package:ai_career_guide/core/services/notification_service.dart';

final roadmapRepositoryProvider = Provider<RoadmapRepository>((ref) {
  return RoadmapRepositoryImpl(
    RoadmapDataSource(),
    RoadmapFirestoreSource(FirebaseFirestore.instance),
  );
});

class RoadmapState {
  final bool isLoading;
  final List<Milestone> milestones;
  final String? careerPath;
  final String? userGrade;
  final Map<String, String> statusMap;   // milestoneId -> status
  final Map<String, double> progressMap; // milestoneId -> progress
  final GamificationEntity gamification;
  final int peerCount;
  final String? newlyEarnedBadgeId;      // non-null triggers celebration
  final String? message;                 // UI success message

  const RoadmapState({
    this.isLoading = false,
    this.milestones = const [],
    this.careerPath,
    this.userGrade,
    this.statusMap = const {},
    this.progressMap = const {},
    this.gamification = const GamificationEntity(),
    this.peerCount = 0,
    this.newlyEarnedBadgeId,
    this.message,
  });

  /// Effective status for a milestone (user override or template default)
  String effectiveStatus(Milestone m) => statusMap[m.id] ?? m.status;

  /// Effective progress for a milestone
  double effectiveProgress(Milestone m) => progressMap[m.id] ?? m.progress;

  /// Overall completion ratio
  double get overallProgress {
    if (milestones.isEmpty) return 0.0;
    int completed = milestones.where((m) => effectiveStatus(m) == 'completed').length;
    return completed / milestones.length;
  }

  RoadmapState copyWith({
    bool? isLoading,
    List<Milestone>? milestones,
    String? careerPath,
    String? userGrade,
    Map<String, String>? statusMap,
    Map<String, double>? progressMap,
    GamificationEntity? gamification,
    int? peerCount,
    String? newlyEarnedBadgeId,
    String? message,
    bool clearBadge = false,
    bool clearMessage = false,
  }) {
    return RoadmapState(
      isLoading: isLoading ?? this.isLoading,
      milestones: milestones ?? this.milestones,
      careerPath: careerPath ?? this.careerPath,
      userGrade: userGrade ?? this.userGrade,
      statusMap: statusMap ?? this.statusMap,
      progressMap: progressMap ?? this.progressMap,
      gamification: gamification ?? this.gamification,
      peerCount: peerCount ?? this.peerCount,
      newlyEarnedBadgeId: clearBadge ? null : (newlyEarnedBadgeId ?? this.newlyEarnedBadgeId),
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}

class RoadmapNotifier extends StateNotifier<RoadmapState> {
  final RoadmapRepository _repository;
  String? _userId;
  String? _city;

  RoadmapNotifier(this._repository) : super(const RoadmapState());

  void setUserContext(String userId, String? city) {
    _userId = userId;
    _city = city;
  }

  // ─── Load Roadmap ─────────────────────────────────────────────

  Future<void> loadRoadmap(String careerPath, {String? grade}) async {
    state = state.copyWith(isLoading: true, careerPath: careerPath, userGrade: grade);

    List<Milestone> milestones;
    if (grade != null && grade.isNotEmpty) {
      milestones = await _repository.getRoadmapByGrade(careerPath, grade);
    } else {
      milestones = await _repository.getRoadmap(careerPath);
    }

    // Load persisted user progress
    Map<String, String> statusMap = {};
    Map<String, double> progressMap = {};
    if (_userId != null) {
      final saved = await _repository.getProgress(_userId!);
      for (final entry in saved.entries) {
        statusMap[entry.key] = entry.value['status'] as String;
        progressMap[entry.key] = entry.value['progress'] as double;
      }
    }

    state = state.copyWith(
      isLoading: false,
      milestones: milestones,
      statusMap: statusMap,
      progressMap: progressMap,
    );

    // Load gamification & peer count in background
    if (_userId != null) {
      _loadGamification();
      _loadPeerCount(careerPath);
    }
  }

  // ─── Toggle Milestone Completion ──────────────────────────────

  Future<void> toggleMilestoneComplete(String milestoneId) async {
    final currentStatus = state.statusMap[milestoneId] ??
        state.milestones.firstWhere((m) => m.id == milestoneId, orElse: () => const Milestone(id: '', title: '', description: '', status: 'locked')).status;

    final newStatus = currentStatus == 'completed' ? 'in-progress' : 'completed';
    final newProgress = newStatus == 'completed' ? 1.0 : 0.5;

    // Optimistic update
    final updatedStatus = Map<String, String>.from(state.statusMap);
    final updatedProgress = Map<String, double>.from(state.progressMap);
    updatedStatus[milestoneId] = newStatus;
    updatedProgress[milestoneId] = newProgress;
    
    final String msg = newStatus == 'completed' 
        ? 'Milestone marked as COMPLETED! 🎉' 
        : 'Milestone set to IN PROGRESS';

    state = state.copyWith(
      statusMap: updatedStatus, 
      progressMap: updatedProgress,
      message: msg,
    );

    // Persist
    if (_userId != null && state.careerPath != null) {
      try {
        await _repository.saveProgress(_userId!, milestoneId, newStatus, newProgress, state.careerPath!);

        // Gamification: award XP & update streak on completion
        if (newStatus == 'completed') {
          await _awardCompletion(milestoneId);
          await NotificationService().showInstantNotification(
            '🎉 Milestone Completed!',
            'Great job! You just finished a key step in your career journey.',
          );
        }
      } catch (e) {
        // Log error secretly or handle reversal if needed
      }
    }
  }

  // ─── Update Progress Slider ───────────────────────────────────

  Future<void> updateMilestoneProgress(String milestoneId, double progress) async {
    final clampedProgress = progress.clamp(0.0, 1.0);
    String newStatus;
    if (clampedProgress >= 1.0) {
      newStatus = 'completed';
    } else if (clampedProgress > 0.0) {
      newStatus = 'in-progress';
    } else {
      newStatus = 'locked';
    }

    final updatedStatus = Map<String, String>.from(state.statusMap);
    final updatedProgress = Map<String, double>.from(state.progressMap);
    updatedStatus[milestoneId] = newStatus;
    updatedProgress[milestoneId] = clampedProgress;
    state = state.copyWith(statusMap: updatedStatus, progressMap: updatedProgress);

    if (_userId != null && state.careerPath != null) {
      await _repository.saveProgress(_userId!, milestoneId, newStatus, clampedProgress, state.careerPath!);
      if (newStatus == 'completed') {
        await _awardCompletion(milestoneId);
      }
    }
  }

  // ─── Clear badge celebration flag ─────────────────────────────

  void clearNewBadge() {
    state = state.copyWith(clearBadge: true);
  }

  void clearMessage() {
    state = state.copyWith(clearMessage: true);
  }

  // ─── Gamification Logic ───────────────────────────────────────

  Future<void> _awardCompletion(String milestoneId) async {
    if (_userId == null) return;

    var gam = state.gamification;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Streak logic
    int newStreak = gam.currentStreak;
    if (gam.lastActivityDate != null) {
      final lastDay = DateTime(
        gam.lastActivityDate!.year,
        gam.lastActivityDate!.month,
        gam.lastActivityDate!.day,
      );
      final diff = today.difference(lastDay).inDays;
      if (diff == 1) {
        newStreak += 1;
      } else if (diff > 1) {
        newStreak = 1; // streak broken
      }
      // diff == 0 means same day, streak unchanged
    } else {
      newStreak = 1;
    }

    final newLongest = newStreak > gam.longestStreak ? newStreak : gam.longestStreak;
    final newXp = (gam.xpPoints ?? 0) + 50;
    final newLevel = (newXp ~/ 150) + 1;
    final newTotal = gam.totalCompleted + 1;

    // Check for Level Up
    if (newLevel > (gam.level ?? 1)) {
      await NotificationService().showInstantNotification(
        '🆙 level Up!',
        'You reached Level $newLevel! Keep crushing those milestones.',
      );
    }

    // Check if milestone awards a badge
    String? earnedBadgeId;
    final milestone = state.milestones.where((m) => m.id == milestoneId).firstOrNull;
    List<BadgeEntity> updatedBadges = List.from(gam.badges);
    if (milestone?.badgeId != null) {
      final existingIdx = updatedBadges.indexWhere((b) => b.id == milestone!.badgeId);
      if (existingIdx >= 0) {
        if (!updatedBadges[existingIdx].isEarned) {
          updatedBadges[existingIdx] = updatedBadges[existingIdx].copyWith(
            isEarned: true,
            earnedAt: now,
          );
          earnedBadgeId = milestone!.badgeId;
        }
      } else {
        updatedBadges.add(BadgeEntity(
          id: milestone!.badgeId!,
          name: '${milestone.title} Master',
          description: 'Completed "${milestone.title}" milestone',
          iconName: 'emoji_events',
          earnedAt: now,
          isEarned: true,
        ));
        earnedBadgeId = milestone.badgeId;
      }
    }

    // Streak milestones — bonus badges
    if (newStreak == 7 && !updatedBadges.any((b) => b.id == 'badge_7day_streak')) {
      updatedBadges.add(BadgeEntity(
        id: 'badge_7day_streak',
        name: 'Week Warrior',
        description: '7-day streak! Consistency is key.',
        iconName: 'local_fire_department',
        earnedAt: now,
        isEarned: true,
      ));
      earnedBadgeId ??= 'badge_7day_streak';
    }
    if (newStreak == 30 && !updatedBadges.any((b) => b.id == 'badge_30day_streak')) {
      updatedBadges.add(BadgeEntity(
        id: 'badge_30day_streak',
        name: 'Monthly Legend',
        description: '30 days of unbroken progress!',
        iconName: 'military_tech',
        earnedAt: now,
        isEarned: true,
      ));
      earnedBadgeId ??= 'badge_30day_streak';
    }

    final updated = GamificationEntity(
      currentStreak: newStreak,
      longestStreak: newLongest,
      lastActivityDate: now,
      totalCompleted: newTotal,
      badges: updatedBadges,
      level: newLevel,
      xpPoints: newXp,
    );

    state = state.copyWith(
      gamification: updated,
      newlyEarnedBadgeId: earnedBadgeId,
    );

    await _repository.updateGamification(_userId!, updated);
  }

  Future<void> _loadGamification() async {
    if (_userId == null) return;
    final gam = await _repository.getGamification(_userId!);
    state = state.copyWith(gamification: gam);
  }

  Future<void> _loadPeerCount(String careerPath) async {
    final count = await _repository.getPeerCount(careerPath, _city);
    state = state.copyWith(peerCount: count);
  }
}

final roadmapProvider = StateNotifierProvider<RoadmapNotifier, RoadmapState>((ref) {
  final repository = ref.watch(roadmapRepositoryProvider);
  final user = ref.watch(authStateChangesProvider).value;
  final notifier = RoadmapNotifier(repository);

  if (user != null) {
    notifier.setUserContext(user.id, user.city);

    final career = (user.interestField != null && user.interestField!.isNotEmpty)
        ? user.interestField!
        : 'General';
    notifier.loadRoadmap(career, grade: user.grade);
  } else {
    notifier.loadRoadmap('General');
  }

  return notifier;
});
