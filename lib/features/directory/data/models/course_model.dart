import '../../domain/entities/course_entity.dart';
import '../../domain/entities/alumni_story.dart';

class CourseModel extends CourseEntity {
  const CourseModel({
    required super.id,
    required super.name,
    required super.description,
    required super.duration,
    required super.eligibility,
    required super.averageSalary,
    required super.averageSalaryValue,
    required super.stream,
    required super.careerTrack,
    super.requiredDocuments = const [],
    super.videoUrl,
    super.alumniStories,
  });

  // ── From Supabase row ────────────────────────────────────────────────────
  factory CourseModel.fromSupabase(Map<String, dynamic> row) {
    return CourseModel(
      id: row['id']?.toString() ?? '',
      name: row['name'] ?? '',
      description: row['description'] ?? '',
      duration: row['duration'] ?? '',
      eligibility: row['eligibility'] ?? '',
      averageSalary: row['average_salary'] ?? '',
      averageSalaryValue: row['average_salary_value'] ?? 0,
      stream: row['stream'] ?? 'General',
      careerTrack: row['career_track'] ?? row['category'] ?? 'Other',
      requiredDocuments: List<String>.from(row['required_documents'] ?? []),
      videoUrl: row['video_url'],
      alumniStories: const [],
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'name': name,
      'description': description,
      'duration': duration,
      'eligibility': eligibility,
      'average_salary': averageSalary,
      'average_salary_value': averageSalaryValue,
      'stream': stream,
      'career_track': careerTrack,
      'required_documents': requiredDocuments,
      'video_url': videoUrl,
    };
  }

  factory CourseModel.fromEntity(CourseEntity entity) {
    return CourseModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      duration: entity.duration,
      eligibility: entity.eligibility,
      averageSalary: entity.averageSalary,
      averageSalaryValue: entity.averageSalaryValue,
      stream: entity.stream,
      careerTrack: entity.careerTrack,
      requiredDocuments: entity.requiredDocuments,
      videoUrl: entity.videoUrl,
      alumniStories: entity.alumniStories,
    );
  }
}

class AlumniStoryModel extends AlumniStory {
  const AlumniStoryModel({
    required super.id,
    required super.name,
    required super.role,
    required super.company,
    required super.imageUrl,
    required super.quote,
    required super.qna,
  });

  factory AlumniStoryModel.fromMap(Map<String, dynamic> map) {
    return AlumniStoryModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      role: map['role'] ?? '',
      company: map['company'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      quote: map['quote'] ?? '',
      qna: Map<String, String>.from(map['qna'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'role': role, 'company': company, 'imageUrl': imageUrl, 'quote': quote, 'qna': qna};
  }

  factory AlumniStoryModel.fromEntity(AlumniStory entity) {
    return AlumniStoryModel(id: entity.id, name: entity.name, role: entity.role, company: entity.company, imageUrl: entity.imageUrl, quote: entity.quote, qna: entity.qna);
  }
}
