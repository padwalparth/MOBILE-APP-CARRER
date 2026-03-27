import 'package:equatable/equatable.dart';

class QuizQuestion extends Equatable {
  final String id;
  final String text;
  final List<String> options;
  final String category; // e.g., 'RIASEC_R', 'Skill_Math', 'Academic_Sci'

  const QuizQuestion({
    required this.id,
    required this.text,
    required this.options,
    required this.category,
  });

  @override
  List<Object?> get props => [id, text, options, category];
}
