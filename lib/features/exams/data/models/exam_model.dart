import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/exam_entity.dart';

class ExamModel extends EntranceExam {
  const ExamModel({
    required super.id,
    required super.name,
    required super.description,
    required super.date,
    required super.category,
    required super.websiteUrl,
  });

  factory ExamModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ExamModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      category: data['category'] ?? '',
      websiteUrl: data['websiteUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'date': Timestamp.fromDate(date),
      'category': category,
      'websiteUrl': websiteUrl,
    };
  }

  factory ExamModel.fromEntity(EntranceExam exam) {
    return ExamModel(
      id: exam.id,
      name: exam.name,
      description: exam.description,
      date: exam.date,
      category: exam.category,
      websiteUrl: exam.websiteUrl,
    );
  }
}
