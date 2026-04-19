import '../../domain/entities/scholarship_entity.dart';

class ScholarshipModel extends ScholarshipEntity {
  const ScholarshipModel({
    required super.id,
    required super.title,
    required super.provider,
    required super.amount,
    required super.eligibility,
    required super.deadline,
    required super.applyUrl,
    required super.category,
  });

  // ── From Supabase row ────────────────────────────────────────────────────
  factory ScholarshipModel.fromSupabase(Map<String, dynamic> row) {
    return ScholarshipModel(
      id: row['id']?.toString() ?? '',
      title: row['title'] ?? '',
      provider: row['provider'] ?? '',
      amount: row['amount'] ?? '',
      eligibility: row['eligibility'] ?? '',
      deadline: row['deadline'] ?? '',
      applyUrl: row['apply_url'] ?? '',
      category: row['category'] ?? '',
    );
  }

  factory ScholarshipModel.fromEntity(ScholarshipEntity entity) {
    return ScholarshipModel(
      id: entity.id,
      title: entity.title,
      provider: entity.provider,
      amount: entity.amount,
      eligibility: entity.eligibility,
      deadline: entity.deadline,
      applyUrl: entity.applyUrl,
      category: entity.category,
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'title': title,
      'provider': provider,
      'amount': amount,
      'eligibility': eligibility,
      'deadline': deadline,
      'apply_url': applyUrl,
      'category': category,
    };
  }
}
