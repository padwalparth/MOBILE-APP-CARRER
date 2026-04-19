import '../../domain/entities/exam_entity.dart';

class ExamModel extends EntranceExam {
  const ExamModel({
    required super.id,
    required super.name,
    required super.description,
    required super.date,
    super.registrationDeadline,
    required super.category,
    required super.websiteUrl,
    super.mockTestLink,
    super.practiceQuestions,
    super.minPercentage,
    super.requiredSubjects,
    super.syllabus,
    super.applicationFee,
    super.eligibilityCriteria,
  });

  // ── From Supabase row ────────────────────────────────────────────────────
  factory ExamModel.fromSupabase(Map<String, dynamic> row) {
    return ExamModel(
      id: row['id']?.toString() ?? '',
      name: row['name'] ?? '',
      description: row['description'] ?? '',
      date: DateTime.tryParse(row['exam_date'] ?? '') ?? DateTime.now(),
      registrationDeadline: row['registration_deadline'] != null
          ? DateTime.tryParse(row['registration_deadline'])
          : null,
      category: row['category'] ?? '',
      websiteUrl: row['website_url'] ?? '',
      mockTestLink: row['mock_test_link'],
      practiceQuestions: row['practice_questions'] != null
          ? List<String>.from(row['practice_questions'])
          : null,
      minPercentage: (row['min_percentage'] as num?)?.toDouble(),
      requiredSubjects: row['required_subjects'] != null
          ? List<String>.from(row['required_subjects'])
          : null,
      syllabus: row['syllabus'],
      applicationFee: row['application_fee'],
      eligibilityCriteria: row['eligibility_criteria'],
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'name': name,
      'description': description,
      'exam_date': date.toIso8601String(),
      'registration_deadline': registrationDeadline?.toIso8601String(),
      'category': category,
      'website_url': websiteUrl,
      'mock_test_link': mockTestLink,
      'practice_questions': practiceQuestions,
      'min_percentage': minPercentage,
      'required_subjects': requiredSubjects,
      'syllabus': syllabus,
      'application_fee': applicationFee,
      'eligibility_criteria': eligibilityCriteria,
    };
  }

  factory ExamModel.fromEntity(EntranceExam exam) {
    return ExamModel(
      id: exam.id,
      name: exam.name,
      description: exam.description,
      date: exam.date,
      registrationDeadline: exam.registrationDeadline,
      category: exam.category,
      websiteUrl: exam.websiteUrl,
      mockTestLink: exam.mockTestLink,
      practiceQuestions: exam.practiceQuestions,
      minPercentage: exam.minPercentage,
      requiredSubjects: exam.requiredSubjects,
      syllabus: exam.syllabus,
      applicationFee: exam.applicationFee,
      eligibilityCriteria: exam.eligibilityCriteria,
    );
  }
}
