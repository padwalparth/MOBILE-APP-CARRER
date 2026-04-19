import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/gamification_model.dart';
import '../../domain/entities/gamification_entity.dart';

class RoadmapFirestoreSource {
  final FirebaseFirestore _firestore;

  RoadmapFirestoreSource(this._firestore);

  // ─── Milestone Progress ─────────────────────────────────────────

  /// Save progress for a single milestone
  Future<void> saveProgress(
    String userId,
    String milestoneId,
    String status,
    double progress,
    String careerPath,
  ) async {
    await _firestore
        .collection('roadmap_progress')
        .doc(userId)
        .collection('milestones')
        .doc(milestoneId)
        .set({
      'status': status,
      'progress': progress,
      'careerPath': careerPath,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Also update the parent doc with the career path for peer queries
    await _firestore.collection('roadmap_progress').doc(userId).set({
      'careerPath': careerPath,
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Load all milestone progress for a user
  Future<Map<String, Map<String, dynamic>>> getProgress(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('roadmap_progress')
          .doc(userId)
          .collection('milestones')
          .get();

      final Map<String, Map<String, dynamic>> result = {};
      for (final doc in snapshot.docs) {
        result[doc.id] = {
          'status': doc.data()['status'] ?? 'locked',
          'progress': (doc.data()['progress'] as num?)?.toDouble() ?? 0.0,
        };
      }
      return result;
    } catch (e) {
      // Graceful fallback for permission-denied or any Firestore error
      // Returns empty progress so the UI shows 0% instead of infinite loading
      return {};
    }
  }

  // ─── Gamification ───────────────────────────────────────────────

  /// Load gamification data for a user
  Future<GamificationEntity> getGamification(String userId) async {
    try {
      final doc = await _firestore.collection('user_gamification').doc(userId).get();
      if (!doc.exists || doc.data() == null) {
        return GamificationModel.empty;
      }
      return GamificationModel.fromFirestore(doc.data()!);
    } catch (e) {
      // Graceful fallback for permission-denied
      return GamificationModel.empty;
    }
  }

  /// Persist gamification data
  Future<void> updateGamification(String userId, GamificationEntity data) async {
    final model = GamificationModel.fromEntity(data);
    await _firestore
        .collection('user_gamification')
        .doc(userId)
        .set(model.toFirestore(), SetOptions(merge: true));
  }

  // ─── Peer Count ─────────────────────────────────────────────────

  /// Count users following the same career roadmap, optionally in the same city
  Future<int> getPeerCount(String careerPath, String? city) async {
    try {
      Query query = _firestore
          .collection('roadmap_progress')
          .where('careerPath', isEqualTo: careerPath);

      if (city != null && city.isNotEmpty) {
        query = query.where('city', isEqualTo: city);
      }

      final snapshot = await query.count().get();
      return snapshot.count ?? 0;
    } catch (_) {
      // Graceful fallback if index not ready or permission issue
      return 0;
    }
  }
}
