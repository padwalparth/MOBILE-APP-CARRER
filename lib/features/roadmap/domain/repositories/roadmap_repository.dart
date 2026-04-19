import '../entities/milestone.dart';
import '../entities/gamification_entity.dart';

abstract class RoadmapRepository {
  /// Get base roadmap milestones for a career path
  Future<List<Milestone>> getRoadmap(String careerPath);

  /// Get grade-filtered roadmap milestones
  Future<List<Milestone>> getRoadmapByGrade(String careerPath, String grade);

  /// Legacy stub — kept for backward compatibility
  Future<void> updateMilestoneStatus(String milestoneId, String status, double progress);

  /// Persist a user's progress on a specific milestone to Firestore
  Future<void> saveProgress(String userId, String milestoneId, String status, double progress, String careerPath);

  /// Load all persisted milestone progress for a user
  Future<Map<String, Map<String, dynamic>>> getProgress(String userId);

  /// Load gamification data for a user
  Future<GamificationEntity> getGamification(String userId);

  /// Persist gamification data for a user
  Future<void> updateGamification(String userId, GamificationEntity data);

  /// Count how many users follow the same career roadmap, optionally in same city
  Future<int> getPeerCount(String careerPath, String? city);
}
