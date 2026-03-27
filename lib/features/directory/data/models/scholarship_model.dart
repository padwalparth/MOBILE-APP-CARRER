import 'package:cloud_firestore/cloud_firestore.dart';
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

  factory ScholarshipModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ScholarshipModel(
      id: doc.id,
      title: data['title'] ?? '',
      provider: data['provider'] ?? '',
      amount: data['amount'] ?? '',
      eligibility: data['eligibility'] ?? '',
      deadline: data['deadline'] ?? '',
      applyUrl: data['applyUrl'] ?? '',
      category: data['category'] ?? '',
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

  Map<String, dynamic> toDocument() {
    return {
      'title': title,
      'provider': provider,
      'amount': amount,
      'eligibility': eligibility,
      'deadline': deadline,
      'applyUrl': applyUrl,
      'category': category,
    };
  }
}
