import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/course_entity.dart';
import '../repositories/directory_repository.dart';

class GetCoursesUseCase {
  final DirectoryRepository _repository;

  GetCoursesUseCase(this._repository);

  Future<Either<Failure, List<CourseEntity>>> call({String? category}) {
    return _repository.getCourses(category: category);
  }
}
