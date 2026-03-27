import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/course_entity.dart';

class CourseModel extends CourseEntity {
  const CourseModel({
    required super.id,
    required super.name,
    required super.description,
    required super.duration,
    required super.eligibility,
    required super.averageSalary,
  });

  factory CourseModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CourseModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      duration: data['duration'] ?? '',
      eligibility: data['eligibility'] ?? '',
      averageSalary: data['averageSalary'] ?? '',
    );
  }

  Map<String, dynamic> toDocument() {
    return {
      'name': name,
      'description': description,
      'duration': duration,
      'eligibility': eligibility,
      'averageSalary': averageSalary,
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
    );
  }
}
