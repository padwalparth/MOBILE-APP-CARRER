import '../../domain/entities/milestone.dart';
import '../../domain/entities/resource_link.dart';

class MilestoneModel extends Milestone {
  const MilestoneModel({
    required super.id,
    required super.title,
    required super.description,
    required super.status,
    super.progress,
    super.requiredSkills,
    super.resourceLinks,
    super.gradeTarget,
    super.badgeId,
  });

  factory MilestoneModel.fromJson(Map<String, dynamic> json) {
    return MilestoneModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      status: json['status'],
      progress: (json['progress'] as num).toDouble(),
      requiredSkills: List<String>.from(json['requiredSkills'] ?? []),
      resourceLinks: (json['resourceLinks'] as List<dynamic>?)
              ?.map((r) => ResourceLink(
                    title: r['title'] ?? '',
                    url: r['url'] ?? '',
                    type: ResourceType.values.firstWhere(
                      (t) => t.name == r['type'],
                      orElse: () => ResourceType.website,
                    ),
                  ))
              .toList() ??
          [],
      gradeTarget: json['gradeTarget'],
      badgeId: json['badgeId'],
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
      'resourceLinks': resourceLinks
          .map((r) => {
                'title': r.title,
                'url': r.url,
                'type': r.type.name,
              })
          .toList(),
      'gradeTarget': gradeTarget,
      'badgeId': badgeId,
    };
  }
}
