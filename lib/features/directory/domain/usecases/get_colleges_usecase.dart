import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/college_entity.dart';
import '../repositories/directory_repository.dart';

class GetCollegesUseCase {
  final DirectoryRepository _repository;

  GetCollegesUseCase(this._repository);

  Future<Either<Failure, List<CollegeEntity>>> call({String? category}) {
    return _repository.getColleges(category: category);
  }
}
