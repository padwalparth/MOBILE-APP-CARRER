import 'package:flutter_test/flutter_test.dart';
import 'package:ai_career_guide/features/bot/data/repositories/pathway_iq_engine.dart';
import 'package:ai_career_guide/features/bot/domain/entities/chat_message.dart';
import 'package:ai_career_guide/core/services/open_router_service.dart';

class MockOpenRouterService implements OpenRouterService {
  String response = 'Mock AI Response';
  @override
  Future<String> getChatCompletion(List<Map<String, String>> messages, {String? model}) async {
    return response;
  }

  @override
  Stream<String> streamChatCompletion(List<Map<String, String>> messages, {String? model}) {
    return Stream.value(response);
  }

  @override
  Future<Map<String, dynamic>> getJsonCompletion(List<Map<String, String>> messages, {String? model}) async {
    return {'mock': 'response'};
  }
}

void main() {
  late PathwayIQEngine engine;
  late MockOpenRouterService mockAi;

  setUp(() {
    mockAi = MockOpenRouterService();
    engine = PathwayIQEngine(aiService: mockAi);
  });

  group('PathwayIQEngine Onboarding Flow', () {
    test('startSession should return Q1 and set onboardingStep to 1', () {
      final msg = engine.startSession();
      
      expect(msg.text, contains('Q1 of 3'));
      expect(msg.messageType, MessageType.quickReplies);
      expect(msg.quickReplies, isNotEmpty);
      expect(engine.onboardingStep, 1);
    });

    test('answering Q1 sets class and transitions to Q2', () async {
      engine.startSession();
      final msg = await engine.process('Class 12 (Science)', 'test_uid');
      
      expect(engine.studentClass, 'Class 12 (Science)');
      expect(engine.onboardingStep, 2);
      expect(msg.text, contains('Q2 of 3'));
      expect(msg.messageType, MessageType.quickReplies);
    });

    test('answering Q2 sets subject and transitions to Q3', () async {
      engine.startSession();
      await engine.process('Class 12 (Science)', 'test_uid');
      final msg = await engine.process('Maths', 'test_uid');
      
      expect(engine.favSubject, 'Maths');
      expect(engine.onboardingStep, 3);
      expect(msg.text, contains('Q3 of 3'));
    });

    test('answering Q3 completes onboarding and shows recommendations', () async {
      engine.startSession();
      await engine.process('Class 12 (Science)', 'test_uid');
      await engine.process('Maths', 'test_uid');
      final msg = await engine.process('Space', 'test_uid');
      
      expect(engine.curiosity, 'Space');
      expect(engine.onboardingStep, 4);
      expect(engine.currentPhase, 'recommend');
      expect(msg.messageType, MessageType.careerTracks);
      expect(msg.careerTracks!.length, 3);
    });
  });

  group('PathwayIQEngine Post-Onboarding', () {
    setUp(() async {
      engine.startSession();
      await engine.process('Class 12 (Science)', 'test_uid');
      await engine.process('Maths', 'test_uid');
      await engine.process('Space', 'test_uid');
    });

    test('picking a career track triggers deep dive and skill gap', () async {
      final track = engine.recommendedTracks!.first;
      final msg = await engine.process(track.name, 'test_uid');
      
      expect(engine.selectedTrack, track);
      expect(engine.currentPhase, 'skillgap');
      expect(msg.text, contains(track.name));
      expect(msg.text, contains('Salary Range'));
    });

    test('answering skill gap triggers final analysis', () async {
      final track = engine.recommendedTracks!.first;
      await engine.process(track.name, 'test_uid');
      final msg = await engine.process('I know a little bit', 'test_uid');
      
      expect(engine.currentPhase, 'freeform');
      expect(msg.messageType, MessageType.skillGap);
    });

    test('requesting roadmap returns roadmap card', () async {
      final msg = await engine.process('roadmap', 'test_uid');
      
      expect(msg.messageType, MessageType.roadmapCard);
      expect(msg.roadmapMilestones, isNotEmpty);
    });

    test('requesting alternate you returns simulation', () async {
      final msg = await engine.process('show me alternate you', 'test_uid');
      
      expect(msg.text, contains('Alternate You Simulation'));
    });

    test('restarting session resets everything', () async {
      await engine.process('restart', 'test_uid');
      
      expect(engine.onboardingStep, 1);
      expect(engine.studentClass, isNull);
      expect(engine.currentPhase, 'onboarding');
    });
  });

  group('PathwayIQEngine AI & Interview Mode', () {
    setUp(() async {
      engine.startSession();
      await engine.process('12', 'test_uid');
      await engine.process('Maths', 'test_uid');
      await engine.process('Space', 'test_uid');
      await engine.process('Software Engineering', 'test_uid'); 
      await engine.process('Beginner', 'test_uid'); 
    });

    test('freeform query uses AI service', () async {
      mockAi.response = 'Custom AI Advice';
      final msg = await engine.process('How to start coding?', 'test_uid');
      
      expect(msg.text, 'Custom AI Advice');
      expect(engine.currentPhase, 'freeform');
    });

    test('enabling mock interview switches phase and persona', () async {
      engine.toggleMockInterview(true);
      expect(engine.currentPhase, 'interview');
      expect(engine.isInInterviewMode, isTrue);

      mockAi.response = 'Hello, I am your recruiter.';
      final msg = await engine.process('Start', 'test_uid');
      expect(msg.text, 'Hello, I am your recruiter.');
    });

    test('disabling mock interview returns to freeform', () async {
      engine.toggleMockInterview(true);
      engine.toggleMockInterview(false);
      expect(engine.currentPhase, 'freeform');
      expect(engine.isInInterviewMode, isFalse);
    });
  });
}
