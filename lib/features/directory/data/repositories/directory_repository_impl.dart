import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/college_entity.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/entities/scholarship_entity.dart';
import '../../domain/repositories/directory_repository.dart';
import '../models/college_model.dart';
import '../models/course_model.dart';
import '../models/scholarship_model.dart';

class DirectoryRepositoryImpl implements DirectoryRepository {
  final FirebaseFirestore _firestore;

  DirectoryRepositoryImpl(this._firestore);

  @override
  Future<Either<Failure, List<CourseEntity>>> getCourses({String? category}) async {
    try {
      Query query = _firestore.collection('courses');
      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }
      final querySnapshot = await query.get();
      final courses = querySnapshot.docs
          .map((doc) => CourseModel.fromFirestore(doc))
          .toList();
      return right(courses);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CollegeEntity>>> getColleges({String? category}) async {
    try {
      Query query = _firestore.collection('colleges');
      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }
      final querySnapshot = await query.get();
      final colleges = querySnapshot.docs
          .map((doc) => CollegeModel.fromFirestore(doc))
          .toList();
      return right(colleges);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ScholarshipEntity>>> getScholarships({String? category}) async {
    try {
      Query query = _firestore.collection('scholarships');
      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }
      final querySnapshot = await query.get();
      final scholarships = querySnapshot.docs
          .map((doc) => ScholarshipModel.fromFirestore(doc))
          .toList();
      return right(scholarships);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<void> addCourse(CourseEntity course) async {
    final model = CourseModel.fromEntity(course);
    await _firestore.collection('courses').add(model.toDocument());
  }

  @override
  Future<void> addCollege(CollegeEntity college) async {
    final model = CollegeModel.fromEntity(college);
    await _firestore.collection('colleges').add(model.toDocument());
  }

  @override
  Future<void> addScholarship(ScholarshipEntity scholarship) async {
    final model = ScholarshipModel.fromEntity(scholarship);
    await _firestore.collection('scholarships').add(model.toDocument());
  }
}
