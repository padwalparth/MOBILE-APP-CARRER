import 'package:equatable/equatable.dart';
import 'alumni_story.dart';

class CourseEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final String duration;
  final String eligibility;
  final String averageSalary;
  final int averageSalaryValue; // For filtering
  final String stream; // Science, Commerce, Arts
  final String careerTrack; // Engineering, Medical, Design, etc.
  final List<String> requiredDocuments; // E.g., ['12th Marksheet', 'CET Scorecard']
  final String? videoUrl; // Day in the life
  final List<AlumniStory> alumniStories;

  const CourseEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.duration,
    required this.eligibility,
    required this.averageSalary,
    required this.averageSalaryValue,
    required this.stream,
    required this.careerTrack,
    this.requiredDocuments = const [],
    this.videoUrl,
    this.alumniStories = const [],
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        duration,
        eligibility,
        averageSalary,
        averageSalaryValue,
        stream,
        careerTrack,
        requiredDocuments,
        videoUrl,
        alumniStories,
      ];
}
