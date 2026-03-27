import 'package:equatable/equatable.dart';

class Milestone extends Equatable {
  final String id;
  final String title;
  final String description;
  final String status; // 'locked', 'in-progress', 'completed'
  final double progress; // 0.0 to 1.0
  final List<String> requiredSkills;

  const Milestone({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    this.progress = 0.0,
    this.requiredSkills = const [],
  });

  @override
  List<Object?> get props => [id, title, description, status, progress];
}
