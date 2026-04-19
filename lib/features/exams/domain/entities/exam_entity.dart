import 'package:equatable/equatable.dart';

class EntranceExam extends Equatable {
  final String id;
  final String name;
  final String description;
  final DateTime date;
  final DateTime? registrationDeadline;
  final String category; // 'Engineering', 'Medical', 'Management', etc.
  final String websiteUrl;
  final String? mockTestLink;
  final List<String>? practiceQuestions;
  final double? minPercentage;
  final List<String>? requiredSubjects;
  final String? syllabus;
  final String? applicationFee;
  final String? eligibilityCriteria;

  const EntranceExam({
    required this.id,
    required this.name,
    required this.description,
    required this.date,
    this.registrationDeadline,
    required this.category,
    required this.websiteUrl,
    this.mockTestLink,
    this.practiceQuestions,
    this.minPercentage,
    this.requiredSubjects,
    this.syllabus,
    this.applicationFee,
    this.eligibilityCriteria,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        date,
        registrationDeadline,
        category,
        websiteUrl,
        mockTestLink,
        practiceQuestions,
        minPercentage,
        requiredSubjects,
        syllabus,
        applicationFee,
        eligibilityCriteria,
      ];
}
