import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ai_career_guide/core/services/supabase_service.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/college_entity.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/entities/scholarship_entity.dart';
import '../../domain/repositories/directory_repository.dart';
import '../models/college_model.dart';
import '../models/course_model.dart';
import '../models/scholarship_model.dart';
import '../sources/directory_data_source.dart';

class DirectoryRepositoryImpl implements DirectoryRepository {
  SupabaseClient get _db => SupabaseService.client;

  @override
  Future<Either<Failure, List<CourseEntity>>> getCourses({String? category}) async {
    try {
      List<CourseModel> supabaseCourses = [];
      try {
        final res = await _db.from('courses').select();
        supabaseCourses = (res as List).map((row) => CourseModel.fromSupabase(row)).toList();
      } catch (e) {
        // Fallback to empty if DB table doesn't exist yet
        print('Supabase Courses fetch error: $e');
      }
      
      final allCourses = [...supabaseCourses, ...DirectoryDataSource.courses];
      return right(allCourses);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CollegeEntity>>> getColleges({String? category}) async {
    try {
      List<CollegeModel> supabaseColleges = [];
      try {
        final res = await _db.from('colleges').select();
        supabaseColleges = (res as List).map((row) => CollegeModel.fromSupabase(row)).toList();
      } catch (e) {
        print('Supabase Colleges fetch error: $e');
      }

      final allColleges = [...supabaseColleges, ...DirectoryDataSource.colleges];
      return right(allColleges);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ScholarshipEntity>>> getScholarships({String? category}) async {
    try {
      List<ScholarshipModel> scholarships = [];
      try {
        final res = await _db.from('scholarships').select();
        scholarships = (res as List).map((row) => ScholarshipModel.fromSupabase(row)).toList();
      } catch (e) {
        print('Supabase Scholarships fetch error: $e');
      }

      final allScholarships = [...scholarships, ...DirectoryDataSource.scholarships];
      return right(allScholarships);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<void> addCourse(CourseEntity course) async {
    final model = CourseModel.fromEntity(course);
    await _db.from('courses').insert(model.toSupabase());
  }

  @override
  Future<void> addCollege(CollegeEntity college) async {
    final model = CollegeModel.fromEntity(college);
    await _db.from('colleges').insert(model.toSupabase());
  }

  @override
  Future<void> addScholarship(ScholarshipEntity scholarship) async {
    final model = ScholarshipModel.fromEntity(scholarship);
    await _db.from('scholarships').insert(model.toSupabase());
  }
}
