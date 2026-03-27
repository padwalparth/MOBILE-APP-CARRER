import '../../domain/entities/milestone.dart';

class MilestoneModel extends Milestone {
  const MilestoneModel({
    required super.id,
    required super.title,
    required super.description,
    required super.status,
    super.progress,
    super.requiredSkills,
  });

  factory MilestoneModel.fromJson(Map<String, dynamic> json) {
    return MilestoneModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      status: json['status'],
      progress: (json['progress'] as num).toDouble(),
      requiredSkills: List<String>.from(json['requiredSkills'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status,
      'progress': progress,
      'requiredSkills': requiredSkills,
    };
  }
}
