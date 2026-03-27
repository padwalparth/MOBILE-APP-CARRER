import '../../domain/entities/milestone.dart';
import '../../domain/repositories/roadmap_repository.dart';
import '../sources/roadmap_data_source.dart';

class RoadmapRepositoryImpl implements RoadmapRepository {
  final RoadmapDataSource _dataSource;

  RoadmapRepositoryImpl(this._dataSource);

  @override
  Future<List<Milestone>> getRoadmap(String careerPath) async {
    return await _dataSource.getRoadmap(careerPath);
  }

  @override
  Future<void> updateMilestoneStatus(String milestoneId, String status, double progress) async {
    // In a real app, this would update Firestore
    await Future.delayed(const Duration(milliseconds: 300)); 
  }
}
