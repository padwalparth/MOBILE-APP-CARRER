import 'package:cloud_firestore/cloud_firestore.dart';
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
  });

  factory CollegeModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CollegeModel(
      id: doc.id,
      name: data['name'] ?? '',
      location: data['location'] ?? '',
      affiliation: data['affiliation'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      website: data['website'] ?? '',
      isGovernment: data['isGovernment'] ?? false,
    );
  }

  Map<String, dynamic> toDocument() {
    return {
      'name': name,
      'location': location,
      'affiliation': affiliation,
      'rating': rating,
      'website': website,
      'isGovernment': isGovernment,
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
    );
  }
}
