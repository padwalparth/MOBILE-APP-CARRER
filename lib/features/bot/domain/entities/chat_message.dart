import 'package:equatable/equatable.dart';

/// Types of special bot message payloads
enum MessageType {
  text,
  careerTracks,  // shows 3 career track cards
  quickReplies,  // shows chip buttons
  roadmapCard,   // shows collapsible roadmap
  skillGap,      // skill gap analysis card
  counselorEscalation, // shows "talk to expert" card
}

class CareerFAQ {
  final String question;
  final String answer;

  const CareerFAQ({
    required this.question,
    required this.answer,
  });
}

class CareerTrack {
  final String id;
  final String name;
  final String emoji;
  final String description;
  final String salaryRange;      // e.g. "₹5–25 LPA"
  final String trackType;        // 'common' | 'emerging' | 'hybrid'
  final List<GovernmentInstitution> topInstitutions;
  final List<FreeCourse> freeCourses;
  final String alumniStory;
  final String alternateYouDay;  // "Day at 28" simulation
  final List<CareerFAQ> faqs;    // Profession-specific Q&As

  const CareerTrack({
    required this.id,
    required this.name,
    required this.emoji,
    required this.description,
    required this.salaryRange,
    required this.trackType,
    required this.topInstitutions,
    required this.freeCourses,
    required this.alumniStory,
    required this.alternateYouDay,
    required this.faqs,
  });
}

class GovernmentInstitution {
  final String name;
  final String city;
  final String admissionCriteria;

  const GovernmentInstitution({
    required this.name,
    required this.city,
    required this.admissionCriteria,
  });
}

class FreeCourse {
  final String name;
  final String platform;
  final String url;

  const FreeCourse({
    required this.name,
    required this.platform,
    required this.url,
  });
}

class SkillGapResult {
  final List<String> youHave;
  final List<String> youNeed;
  final String encouragement;

  const SkillGapResult({
    required this.youHave,
    required this.youNeed,
    required this.encouragement,
  });
}

class RoadmapMilestone {
  final String month;
  final String task;
  final String why;

  const RoadmapMilestone({
    required this.month,
    required this.task,
    required this.why,
  });
}

class ChatMessage extends Equatable {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final MessageType messageType;

  // Payloads — only one will be non-null at a time
  final List<CareerTrack>? careerTracks;
  final List<String>? quickReplies;
  final List<RoadmapMilestone>? roadmapMilestones;
  final SkillGapResult? skillGapResult;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.messageType = MessageType.text,
    this.careerTracks,
    this.quickReplies,
    this.roadmapMilestones,
    this.skillGapResult,
  });

  @override
  List<Object?> get props =>
      [id, text, isUser, timestamp, messageType];
}
