import 'package:equatable/equatable.dart';

class AlumniStory extends Equatable {
  final String id;
  final String name;
  final String role;
  final String company;
  final String imageUrl;
  final String quote;
  final Map<String, String> qna; // Question -> Answer mapping

  const AlumniStory({
    required this.id,
    required this.name,
    required this.role,
    required this.company,
    required this.imageUrl,
    required this.quote,
    required this.qna,
  });

  @override
  List<Object?> get props => [id, name, role, company, imageUrl, quote, qna];
}
