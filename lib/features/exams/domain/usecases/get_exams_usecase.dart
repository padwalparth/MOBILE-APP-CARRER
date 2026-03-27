import '../entities/exam_entity.dart';
import '../repositories/exam_repository.dart';

class GetExamsUseCase {
  final ExamRepository repository;

  GetExamsUseCase(this.repository);

  Stream<List<EntranceExam>> call({String? category}) {
    return repository.getExams(category: category);
  }
}
