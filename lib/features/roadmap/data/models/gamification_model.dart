import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/gamification_entity.dart';
import '../../domain/entities/badge_entity.dart';

class GamificationModel extends GamificationEntity {
  const GamificationModel({
    super.currentStreak,
    super.longestStreak,
    super.lastActivityDate,
    super.totalCompleted,
    super.badges,
    super.level,
    super.xpPoints,
  });

  factory GamificationModel.fromFirestore(Map<String, dynamic> data) {
    return GamificationModel(
      currentStreak: data['currentStreak'] ?? 0,
      longestStreak: data['longestStreak'] ?? 0,
      lastActivityDate: data['lastActivityDate'] != null
          ? (data['lastActivityDate'] as Timestamp).toDate()
          : null,
      totalCompleted: data['totalCompleted'] ?? 0,
      badges: (data['badges'] as List<dynamic>?)
              ?.map((b) => BadgeEntity(
                    id: b['id'] ?? '',
                    name: b['name'] ?? '',
                    description: b['description'] ?? '',
                    iconName: b['iconName'] ?? 'star',
                    earnedAt: b['earnedAt'] != null
                        ? (b['earnedAt'] as Timestamp).toDate()
                        : null,
                    isEarned: b['isEarned'] ?? false,
                  ))
              .toList() ??
          [],
      level: data['level'] ?? 1,
      xpPoints: data['xpPoints'] ?? 0,
    );
  }

  factory GamificationModel.fromEntity(GamificationEntity entity) {
    return GamificationModel(
      currentStreak: entity.currentStreak,
      longestStreak: entity.longestStreak,
      lastActivityDate: entity.lastActivityDate,
      totalCompleted: entity.totalCompleted,
      badges: entity.badges,
      level: entity.level,
      xpPoints: entity.xpPoints,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastActivityDate': lastActivityDate != null
          ? Timestamp.fromDate(lastActivityDate!)
          : null,
      'totalCompleted': totalCompleted,
      'badges': badges
          .map((b) => {
                'id': b.id,
                'name': b.name,
                'description': b.description,
                'iconName': b.iconName,
                'earnedAt':
                    b.earnedAt != null ? Timestamp.fromDate(b.earnedAt!) : null,
                'isEarned': b.isEarned,
              })
          .toList(),
      'level': level,
      'xpPoints': xpPoints,
    };
  }

  static const GamificationModel empty = GamificationModel();
}
