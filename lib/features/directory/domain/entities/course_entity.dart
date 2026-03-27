import 'package:equatable/equatable.dart';

class CourseEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final String duration;
  final String eligibility; // e.g., "12th Science > 50%"
  final String averageSalary; // e.g., "3-5 LPA"

  const CourseEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.duration,
    required this.eligibility,
    required this.averageSalary,
  });

  @override
  List<Object?> get props => [id, name, description, duration, eligibility, averageSalary];
}
