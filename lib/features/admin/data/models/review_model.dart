class ReviewModel {
  final String id;
  final String authorName;
  final String targetName;
  final String comment;
  final double rating;
  final String targetType; // 'college' or 'counselor'
  final DateTime timestamp;

  ReviewModel({
    required this.id,
    required this.authorName,
    required this.targetName,
    required this.comment,
    required this.rating,
    required this.targetType,
    required this.timestamp,
  });

  // ── From Supabase row ────────────────────────────────────────────────────
  factory ReviewModel.fromSupabase(Map<String, dynamic> row) {
    return ReviewModel(
      id: row['id']?.toString() ?? '',
      authorName: row['author_name'] ?? 'Anonymous',
      targetName: row['target_name'] ?? 'Unknown',
      comment: row['comment'] ?? '',
      rating: (row['rating'] as num?)?.toDouble() ?? 5.0,
      targetType: row['target_type'] ?? 'college',
      timestamp: DateTime.tryParse(row['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  // ── To Supabase row ──────────────────────────────────────────────────────
  Map<String, dynamic> toSupabase() {
    return {
      'author_name': authorName,
      'target_name': targetName,
      'comment': comment,
      'rating': rating,
      'target_type': targetType,
      'created_at': DateTime.now().toIso8601String(),
    };
  }
}
