import 'package:equatable/equatable.dart';

class CollegeEntity extends Equatable {
  final String id;
  final String name;
  final String location;
  final String affiliation; // e.g., "Pune University"
  final double rating;
  final String website;
  final bool isGovernment;
  final List<String> categories; // e.g., ['Engineering', 'Medical']
  final List<String> streams; // e.g., ['Science', 'Arts']

  const CollegeEntity({
    required this.id,
    required this.name,
    required this.location,
    required this.affiliation,
    required this.rating,
    required this.website,
    this.isGovernment = false,
    this.categories = const [],
    this.streams = const [],
  });

  @override
  List<Object?> get props => [id, name, location, affiliation, rating, website, isGovernment, categories, streams];
}
