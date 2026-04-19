import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/course_entity.dart';

class ComparisonNotifier extends StateNotifier<List<CourseEntity>> {
  ComparisonNotifier() : super([]);

  void toggleSelection(CourseEntity course) {
    if (state.any((c) => c.id == course.id)) {
      state = state.where((c) => c.id != course.id).toList();
    } else {
      if (state.length < 3) {
        state = [...state, course];
      }
    }
  }

  void clear() => state = [];
}

final comparisonProvider = StateNotifierProvider<ComparisonNotifier, List<CourseEntity>>((ref) {
  return ComparisonNotifier();
});
