import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/scholarship_entity.dart';
import '../repositories/directory_repository.dart';

class GetScholarshipsUseCase {
  final DirectoryRepository repository;

  GetScholarshipsUseCase(this.repository);

  Future<Either<Failure, List<ScholarshipEntity>>> call({String? category}) {
    return repository.getScholarships(category: category);
  }
}
