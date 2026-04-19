import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ai_career_guide/core/services/supabase_service.dart';
import '../../domain/entities/exam_entity.dart';
import '../../domain/repositories/exam_repository.dart';
import '../models/exam_model.dart';

class ExamRepositoryImpl implements ExamRepository {
  SupabaseClient get _db => SupabaseService.client;

  @override
  Stream<List<EntranceExam>> getExams({String? category}) async* {
    // Initial load
    yield await _fetchExams(category);

    // Poll for updates every 30 seconds
    await for (final _ in Stream.periodic(const Duration(seconds: 30))) {
      yield await _fetchExams(category);
    }
  }

  Future<List<EntranceExam>> _fetchExams(String? category) async {
    var query = _db.from('exams').select();
    final res = await query;
    final exams = (res as List).map((row) => ExamModel.fromSupabase(row)).toList();
    
    if (category != null && category.trim().isNotEmpty) {
      final normalizedCategory = category.toLowerCase().trim();
      final filtered = exams.where((e) => e.category.toLowerCase().trim() == normalizedCategory).toList();
      
      // If we have specific matches, return them. 
      // Otherwise, return ALL exams so the student isn't stuck with an empty list.
      if (filtered.isNotEmpty) {
        return filtered;
      }
    }
    
    return exams;
  }

  @override
  Future<void> addExam(EntranceExam exam) async {
    final model = ExamModel.fromEntity(exam);
    await _db.from('exams').insert(model.toSupabase());
  }

  @override
  Future<void> updateExam(EntranceExam exam) async {
    final model = ExamModel.fromEntity(exam);
    await _db.from('exams').update(model.toSupabase()).eq('id', exam.id);
  }

  @override
  Future<void> deleteExam(String id) async {
    await _db.from('exams').delete().eq('id', id);
  }
}
