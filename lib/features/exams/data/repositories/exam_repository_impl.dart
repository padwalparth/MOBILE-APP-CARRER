import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/exam_entity.dart';
import '../../domain/repositories/exam_repository.dart';
import '../models/exam_model.dart';

class ExamRepositoryImpl implements ExamRepository {
  final FirebaseFirestore _firestore;

  ExamRepositoryImpl(this._firestore);

  @override
  Stream<List<EntranceExam>> getExams({String? category}) {
    Query query = _firestore.collection('exams');
    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => ExamModel.fromSnapshot(doc)).toList();
    });
  }

  @override
  Future<void> addExam(EntranceExam exam) async {
    final model = ExamModel.fromEntity(exam);
    await _firestore.collection('exams').add(model.toMap());
  }
  
  @override
  Future<void> updateExam(EntranceExam exam) async {
    final model = ExamModel.fromEntity(exam);
    await _firestore.collection('exams').doc(exam.id).update(model.toMap());
  }

  @override
  Future<void> deleteExam(String id) async {
    await _firestore.collection('exams').doc(id).delete();
  }
}
