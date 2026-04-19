import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/document_version.dart';

class ToolsFirestoreRepository {
  final FirebaseFirestore _firestore;

  ToolsFirestoreRepository(this._firestore);

  Future<void> saveVersion(String userId, String toolId, String content, {int? score}) async {
    await _firestore
        .collection('user_toolsData')
        .doc(userId)
        .collection(toolId)
        .add({
      'content': content,
      'timestamp': FieldValue.serverTimestamp(),
      'score': score,
    });
  }

  Future<List<DocumentVersion>> getHistory(String userId, String toolId) async {
    final snapshot = await _firestore
        .collection('user_toolsData')
        .doc(userId)
        .collection(toolId)
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      // Firestore returns Timestamp, we need to convert to ISO string or handle it
      final timestamp = data['timestamp'] as Timestamp?;
      return DocumentVersion(
        id: doc.id,
        content: data['content'] ?? '',
        timestamp: timestamp?.toDate() ?? DateTime.now(),
        score: data['score'],
      );
    }).toList();
  }
}
