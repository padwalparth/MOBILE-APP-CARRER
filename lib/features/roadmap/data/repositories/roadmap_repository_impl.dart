import '../../domain/entities/milestone.dart';
import '../../domain/entities/gamification_entity.dart';
import '../../domain/repositories/roadmap_repository.dart';
import '../sources/roadmap_data_source.dart';
import '../sources/roadmap_firestore_source.dart';

class RoadmapRepositoryImpl implements RoadmapRepository {
  final RoadmapDataSource _dataSource;
  final RoadmapFirestoreSource _firestoreSource;

  RoadmapRepositoryImpl(this._dataSource, this._firestoreSource);

  @override
  Future<List<Milestone>> getRoadmap(String careerPath) async {
    return await _dataSource.getRoadmap(careerPath);
  }

  @override
  Future<List<Milestone>> getRoadmapByGrade(String careerPath, String grade) async {
    return await _dataSource.getRoadmapByGrade(careerPath, grade);
  }

  @override
  Future<void> updateMilestoneStatus(String milestoneId, String status, double progress) async {
    // Legacy stub preserved for backward compatibility
    await Future.delayed(const Duration(milliseconds: 100));
  }

  @override
  Future<void> saveProgress(
    String userId,
    String milestoneId,
    String status,
    double progress,
    String careerPath,
  ) async {
    await _firestoreSource.saveProgress(userId, milestoneId, status, progress, careerPath);
  }

  @override
  Future<Map<String, Map<String, dynamic>>> getProgress(String userId) async {
    return await _firestoreSource.getProgress(userId);
  }

  @override
  Future<GamificationEntity> getGamification(String userId) async {
    return await _firestoreSource.getGamification(userId);
  }

  @override
  Future<void> updateGamification(String userId, GamificationEntity data) async {
    await _firestoreSource.updateGamification(userId, data);
  }

  @override
  Future<int> getPeerCount(String careerPath, String? city) async {
    return await _firestoreSource.getPeerCount(careerPath, city);
  }
}
