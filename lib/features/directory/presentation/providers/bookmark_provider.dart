import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/repositories/bookmark_repository.dart';

final bookmarkRepositoryProvider = Provider<BookmarkRepository>((ref) {
  return BookmarkRepositoryImpl();
});

final bookmarkedIdsProvider = StreamProvider<List<String>>((ref) {
  final user = ref.watch(authStateChangesProvider).value;
  if (user == null) return Stream.value([]);
  
  return ref.watch(bookmarkRepositoryProvider).getBookmarkedCourseIds(user.id);
});

class BookmarkNotifier extends StateNotifier<AsyncValue<void>> {
  final BookmarkRepository _repository;
  final String? uid;

  BookmarkNotifier(this._repository, this.uid) : super(const AsyncValue.data(null));

  Future<void> toggleBookmark(CourseEntity course, bool isBookmarked) async {
    if (uid == null) return;

    state = const AsyncValue.loading();
    try {
      if (isBookmarked) {
        await _repository.removeCourseBookmark(uid!, course.id);
      } else {
        await _repository.bookmarkCourse(uid!, course);
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final bookmarkProvider = StateNotifierProvider<BookmarkNotifier, AsyncValue<void>>((ref) {
  final user = ref.watch(authStateChangesProvider).value;
  return BookmarkNotifier(ref.watch(bookmarkRepositoryProvider), user?.id);
});
