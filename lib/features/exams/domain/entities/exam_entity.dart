import 'package:equatable/equatable.dart';

class EntranceExam extends Equatable {
  final String id;
  final String name;
  final String description;
  final DateTime date;
  final String category; // 'Engineering', 'Medical', 'Management', etc.
  final String websiteUrl;

  const EntranceExam({
    required this.id,
    required this.name,
    required this.description,
    required this.date,
    required this.category,
    required this.websiteUrl,
  });

  @override
  List<Object?> get props => [id, name, description, date, category, websiteUrl];
}
