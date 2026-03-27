import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/course_entity.dart';
import '../entities/college_entity.dart';

import '../entities/scholarship_entity.dart';

abstract class DirectoryRepository {
  Future<Either<Failure, List<CourseEntity>>> getCourses({String? category});
  Future<Either<Failure, List<CollegeEntity>>> getColleges({String? category});
  Future<Either<Failure, List<ScholarshipEntity>>> getScholarships({String? category});
  Future<void> addCourse(CourseEntity course);
  Future<void> addCollege(CollegeEntity college);
  Future<void> addScholarship(ScholarshipEntity scholarship);
}
