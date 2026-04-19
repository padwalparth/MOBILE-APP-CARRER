import 'package:equatable/equatable.dart';
import 'resource_link.dart';

class Milestone extends Equatable {
  final String id;
  final String title;
  final String description;
  final String status; // 'locked', 'in-progress', 'completed'
  final double progress; // 0.0 to 1.0
  final List<String> requiredSkills;
  final List<ResourceLink> resourceLinks;
  final String? gradeTarget; // e.g. '9-10', '11-12', null = all grades
  final String? badgeId;

  const Milestone({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    this.progress = 0.0,
    this.requiredSkills = const [],
    this.resourceLinks = const [],
    this.gradeTarget,
    this.badgeId,
  });

  Milestone copyWith({
    String? id,
    String? title,
    String? description,
    String? status,
    double? progress,
    List<String>? requiredSkills,
    List<ResourceLink>? resourceLinks,
    String? gradeTarget,
    String? badgeId,
  }) {
    return Milestone(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      resourceLinks: resourceLinks ?? this.resourceLinks,
      gradeTarget: gradeTarget ?? this.gradeTarget,
      badgeId: badgeId ?? this.badgeId,
    );
  }

  @override
  List<Object?> get props => [id, title, description, status, progress, resourceLinks, gradeTarget, badgeId];
}
