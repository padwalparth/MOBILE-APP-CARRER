import '../entities/milestone.dart';

abstract class RoadmapRepository {
  Future<List<Milestone>> getRoadmap(String careerPath);
  Future<void> updateMilestoneStatus(String milestoneId, String status, double progress);
}
