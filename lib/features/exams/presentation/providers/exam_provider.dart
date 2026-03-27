import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/exam_entity.dart';
import '../../domain/repositories/exam_repository.dart';
import '../../data/repositories/exam_repository_impl.dart';
import '../../domain/usecases/get_exams_usecase.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

// Dependency Injection
final examRepositoryProvider = Provider<ExamRepository>((ref) {
  return ExamRepositoryImpl(FirebaseFirestore.instance);
});

final getExamsUseCaseProvider = Provider((ref) {
  return GetExamsUseCase(ref.watch(examRepositoryProvider));
});

// State
final examListProvider = StreamProvider<List<EntranceExam>>((ref) {
  final userAsync = ref.watch(authStateChangesProvider);
  final category = userAsync.maybeWhen(
    data: (user) => user?.interestField,
    orElse: () => null,
  );
  
  final getExams = ref.watch(getExamsUseCaseProvider);
  return getExams(category: category);
});
