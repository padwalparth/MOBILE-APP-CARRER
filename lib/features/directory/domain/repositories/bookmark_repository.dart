import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ai_career_guide/core/services/supabase_service.dart';
import '../entities/course_entity.dart';
import '../../data/models/course_model.dart';

abstract class BookmarkRepository {
  Future<void> bookmarkCourse(String uid, CourseEntity course);
  Future<void> removeCourseBookmark(String uid, String courseId);
  Stream<List<String>> getBookmarkedCourseIds(String uid);
}

class BookmarkRepositoryImpl implements BookmarkRepository {
  SupabaseClient get _db => SupabaseService.client;

  @override
  Future<void> bookmarkCourse(String uid, CourseEntity course) async {
    final model = CourseModel.fromEntity(course);
    await _db.from('course_bookmarks').upsert({
      'user_id': uid,
      'course_id': course.id,
      'course_name': model.name,
      'course_data': model.toSupabase(),
      'created_at': DateTime.now().toIso8601String(),
    }, onConflict: 'user_id, course_id');
  }

  @override
  Future<void> removeCourseBookmark(String uid, String courseId) async {
    await _db
        .from('course_bookmarks')
        .delete()
        .eq('user_id', uid)
        .eq('course_id', courseId);
  }

  @override
  Stream<List<String>> getBookmarkedCourseIds(String uid) async* {
    // Initial fetch
    yield await _fetchBookmarkIds(uid);
    // Poll
    await for (final _ in Stream.periodic(const Duration(seconds: 15))) {
      yield await _fetchBookmarkIds(uid);
    }
  }

  Future<List<String>> _fetchBookmarkIds(String uid) async {
    try {
      final res = await _db
          .from('course_bookmarks')
          .select('course_id')
          .eq('user_id', uid);
      return (res as List).map((r) => r['course_id'].toString()).toList();
    } catch (e) {
      return [];
    }
  }
}
