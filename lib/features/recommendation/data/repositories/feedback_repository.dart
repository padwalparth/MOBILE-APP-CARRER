import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/recommendation_signal.dart';

abstract class FeedbackRepository {
  Future<void> sendFeedback(RecommendationFeedback feedback);
  Future<void> logOutcome(CareerOutcome outcome);
}

class FeedbackRepositoryImpl implements FeedbackRepository {
  final FirebaseFirestore _firestore;

  FeedbackRepositoryImpl(this._firestore);

  @override
  Future<void> sendFeedback(RecommendationFeedback feedback) async {
    try {
      await _firestore.collection('recommendation_feedback').add(feedback.toMap());
    } catch (e) {
      print('Feedback Error: $e');
    }
  }

  @override
  Future<void> logOutcome(CareerOutcome outcome) async {
    try {
      await _firestore
          .collection('career_outcomes')
          .doc('${outcome.userId}_${outcome.careerName}')
          .set(outcome.toMap());
    } catch (e) {
      print('Outcome Logging Error: $e');
    }
  }
}
