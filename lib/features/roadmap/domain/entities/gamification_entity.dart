import 'package:equatable/equatable.dart';
import 'badge_entity.dart';

class GamificationEntity extends Equatable {
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastActivityDate;
  final int totalCompleted;
  final List<BadgeEntity> badges;
  final int level;
  final int xpPoints;

  const GamificationEntity({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastActivityDate,
    this.totalCompleted = 0,
    this.badges = const [],
    this.level = 1,
    this.xpPoints = 0,
  });

  /// XP needed to reach the next level (grows each level)
  int get xpForNextLevel => level * 150;

  /// Progress fraction towards next level (0.0 – 1.0)
  double get levelProgress {
    final needed = xpForNextLevel;
    if (needed == 0) return 1.0;
    return (xpPoints % needed) / needed;
  }

  int get earnedBadgeCount => badges.where((b) => b.isEarned).length;

  GamificationEntity copyWith({
    int? currentStreak,
    int? longestStreak,
    DateTime? lastActivityDate,
    int? totalCompleted,
    List<BadgeEntity>? badges,
    int? level,
    int? xpPoints,
  }) {
    return GamificationEntity(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActivityDate: lastActivityDate ?? this.lastActivityDate,
      totalCompleted: totalCompleted ?? this.totalCompleted,
      badges: badges ?? this.badges,
      level: level ?? this.level,
      xpPoints: xpPoints ?? this.xpPoints,
    );
  }

  @override
  List<Object?> get props => [
        currentStreak,
        longestStreak,
        lastActivityDate,
        totalCompleted,
        badges,
        level,
        xpPoints,
      ];
}
