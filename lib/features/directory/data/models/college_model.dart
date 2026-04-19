import '../../domain/entities/college_entity.dart';

class CollegeModel extends CollegeEntity {
  const CollegeModel({
    required super.id,
    required super.name,
    required super.location,
    required super.affiliation,
    required super.rating,
    required super.website,
    super.isGovernment = false,
    super.categories = const [],
    super.streams = const [],
  });

  // ── From Supabase row ────────────────────────────────────────────────────
  factory CollegeModel.fromSupabase(Map<String, dynamic> row) {
    return CollegeModel(
      id: row['id']?.toString() ?? '',
      name: row['name'] ?? '',
      location: row['location'] ?? '',
      affiliation: row['affiliation'] ?? '',
      rating: (row['rating'] as num?)?.toDouble() ?? 0.0,
      website: row['website'] ?? '',
      isGovernment: row['is_government'] ?? false,
      categories: row['category'] != null ? [row['category'].toString()] : [],
      streams: List<String>.from(row['streams'] ?? []),
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'name': name,
      'location': location,
      'affiliation': affiliation,
      'rating': rating,
      'website': website,
      'is_government': isGovernment,
      'category': categories.isNotEmpty ? categories.first : null,
      'streams': streams,
    };
  }

  factory CollegeModel.fromEntity(CollegeEntity entity) {
    return CollegeModel(
      id: entity.id,
      name: entity.name,
      location: entity.location,
      affiliation: entity.affiliation,
      rating: entity.rating,
      website: entity.website,
      isGovernment: entity.isGovernment,
      categories: entity.categories,
      streams: entity.streams,
    );
  }
}
