import '../entities/exam_entity.dart';

abstract class ExamRepository {
  Stream<List<EntranceExam>> getExams({String? category});
  Future<void> addExam(EntranceExam exam);
  Future<void> updateExam(EntranceExam exam);
  Future<void> deleteExam(String id);
}
