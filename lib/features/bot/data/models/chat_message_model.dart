import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/chat_message.dart';

class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    required super.text,
    required super.isUser,
    required super.timestamp,
    super.messageType = MessageType.text,
    super.careerTracks,
    super.quickReplies,
    super.roadmapMilestones,
    super.skillGapResult,
  });

  factory ChatMessageModel.fromMap(Map<String, dynamic> map) {
    return ChatMessageModel(
      id: map['id'] ?? '',
      text: map['text'] ?? '',
      isUser: map['isUser'] ?? false,
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      messageType: MessageType.values.firstWhere(
        (e) => e.toString() == map['messageType'],
        orElse: () => MessageType.text,
      ),
      careerTracks: map['careerTracks'] != null
          ? (map['careerTracks'] as List)
              .map<CareerTrack>((e) => CareerTrack(
                    id: e['id'],
                    name: e['name'],
                    emoji: e['emoji'],
                    description: e['description'],
                    salaryRange: e['salaryRange'],
                    trackType: e['trackType'],
                    topInstitutions: (e['topInstitutions'] as List)
                        .map((i) => GovernmentInstitution(
                              name: i['name'],
                              city: i['city'],
                              admissionCriteria: i['admissionCriteria'],
                            ))
                        .toList(),
                    freeCourses: (e['freeCourses'] as List)
                        .map((c) => FreeCourse(
                              name: c['name'],
                              platform: c['platform'],
                              url: c['url'],
                            ))
                        .toList(),
                    alumniStory: e['alumniStory'],
                    alternateYouDay: e['alternateYouDay'],
                    faqs: (e['faqs'] as List? ?? [])
                        .map((f) => CareerFAQ(
                              question: f['question'],
                              answer: f['answer'],
                            ))
                        .toList(),
                  ))
              .toList()
          : null,
      quickReplies: map['quickReplies'] != null
          ? List<String>.from(map['quickReplies'])
          : null,
      roadmapMilestones: map['roadmapMilestones'] != null
          ? (map['roadmapMilestones'] as List)
              .map((e) => RoadmapMilestone(
                    month: e['month'],
                    task: e['task'],
                    why: e['why'],
                  ))
              .toList()
          : null,
      skillGapResult: map['skillGapResult'] != null
          ? SkillGapResult(
              youHave: List<String>.from(map['skillGapResult']['youHave']),
              youNeed: List<String>.from(map['skillGapResult']['youNeed']),
              encouragement: map['skillGapResult']['encouragement'],
            )
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'isUser': isUser,
      'timestamp': Timestamp.fromDate(timestamp),
      'messageType': messageType.toString(),
      'careerTracks': careerTracks?.map((e) => {
            'id': e.id,
            'name': e.name,
            'emoji': e.emoji,
            'description': e.description,
            'salaryRange': e.salaryRange,
            'trackType': e.trackType,
            'topInstitutions': e.topInstitutions.map((i) => {
                  'name': i.name,
                  'city': i.city,
                  'admissionCriteria': i.admissionCriteria,
                }).toList(),
            'freeCourses': e.freeCourses.map((c) => {
                  'name': c.name,
                  'platform': c.platform,
                  'url': c.url,
                }).toList(),
            'alumniStory': e.alumniStory,
            'alternateYouDay': e.alternateYouDay,
            'faqs': e.faqs.map((f) => {
                  'question': f.question,
                  'answer': f.answer,
                }).toList(),
          }).toList(),
      'quickReplies': quickReplies,
      'roadmapMilestones': roadmapMilestones?.map((e) => {
            'month': e.month,
            'task': e.task,
            'why': e.why,
          }).toList(),
      'skillGapResult': skillGapResult != null
          ? {
              'youHave': skillGapResult!.youHave,
              'youNeed': skillGapResult!.youNeed,
              'encouragement': skillGapResult!.encouragement,
            }
          : null,
    };
  }
}
