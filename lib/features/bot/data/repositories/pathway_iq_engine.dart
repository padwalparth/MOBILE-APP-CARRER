import 'dart:math';
import 'package:ai_career_guide/features/bot/domain/entities/chat_message.dart';
import 'package:ai_career_guide/features/bot/data/sources/career_data.dart';
import 'package:ai_career_guide/core/services/open_router_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// PathwayIQ Session Engine
/// Maintains session state and generates context-aware responses.
class PathwayIQEngine {
  final OpenRouterService _aiService;

  PathwayIQEngine({OpenRouterService? aiService}) 
      : _aiService = aiService ?? OpenRouterService();

  int onboardingStep = 1; // 0=not started, 1=asked Q1, 2=asked Q2, 3=asked Q3, 4=done
  String? studentClass;
  String? favSubject;
  String? curiosity;
  String currentPhase = 'onboarding'; // onboarding | recommend | skillgap | alternate | roadmap | freeform | interview
  List<CareerTrack>? recommendedTracks;
  CareerTrack? selectedTrack;
  final List<String> interestTags = [];
  
  // Memory fields
  String? userName;
  String? userGoal;
  
  // Escalation tracking
  int _repetitionCount = 0;
  String? _lastUserMessage;
  bool counselorEscalated = false;

  bool get isInInterviewMode => currentPhase == 'interview';

  void toggleMockInterview(bool active) {
    if (active) {
      currentPhase = 'interview';
      _history.add({'role': 'system', 'content': 'SYSTEM: THE USER HAS ENABLED MOCK INTERVIEW MODE. SWITCH PERSONA TO SENIOR RECRUITER.'});
    } else {
      currentPhase = 'freeform';
      _history.add({'role': 'system', 'content': 'SYSTEM: MOCK INTERVIEW MODE DISABLED. RETURN TO CAREER ADVISOR PERSONA.'});
    }
  }

  // Maintain conversation history for the LLM
  List<Map<String, String>> _history = [];

  Map<String, dynamic> exportState() {
    return {
      'onboardingStep': onboardingStep,
      'studentClass': studentClass,
      'favSubject': favSubject,
      'curiosity': curiosity,
      'currentPhase': currentPhase,
      'userName': userName,
      'userGoal': userGoal,
      'interestTags': interestTags,
      'history': _history,
    };
  }

  void importState(Map<String, dynamic> state) {
    onboardingStep = state['onboardingStep'] ?? 1;
    studentClass = state['studentClass'];
    favSubject = state['favSubject'];
    curiosity = state['curiosity'];
    currentPhase = state['currentPhase'] ?? 'onboarding';
    userName = state['userName'];
    userGoal = state['userGoal'];
    if (state['interestTags'] != null) {
      interestTags.clear();
      interestTags.addAll(List<String>.from(state['interestTags']));
    }
    if (state['history'] != null) {
      _history = (state['history'] as List).map((e) => Map<String, String>.from(e)).toList();
    }
  }

  /// Entry point — call this for every user message.
  Future<ChatMessage> process(String userMessage, String uid) async {
    final lower = userMessage.toLowerCase().trim();
    _tagInterests(userMessage);
    _extractMemory(userMessage);
    
    // Save to Firestore asynchronously
    if (userName != null || userGoal != null) {
      _saveMemory(uid);
    }
    
    _history.add({'role': 'user', 'content': userMessage});
    // Detect language
    final isHindi = _containsHindi(userMessage);

    // Check for special global commands
    if (lower.contains('roadmap') || lower.contains('my plan')) {
      return _generateRoadmap();
    }
    if (lower.contains('alternate you') || lower.contains('day at 28') || lower.contains('compare paths')) {
      return _generateAlternateYou();
    }
    if (lower.contains('restart') || lower.contains('start over') || lower.contains('reset')) {
      _resetSession();
      return _askQ1();
    }

    final escalation = checkEscalation(userMessage);
    if (escalation != null) return escalation;

    switch (currentPhase) {
      case 'onboarding':
        return _handleOnboarding(userMessage);
      case 'recommend':
        return _handleRecommend(userMessage);
      case 'skillgap':
        return _handleSkillGap(userMessage);
      case 'freeform':
      default:
        return await _handleFreeform(userMessage);
    }
  }

  ChatMessage? checkEscalation(String userMessage) {
    final lower = userMessage.toLowerCase().trim();

    // Repetition detection
    if (_lastUserMessage == lower) {
      _repetitionCount++;
    } else {
      _repetitionCount = 0;
    }
    _lastUserMessage = lower;

    // Escalation trigger: Repeated queries or explicit frustration
    final isFrustrated = lower.contains('not helping') || lower.contains('confused') || lower.contains('don''t understand') || lower.contains('help me');
    if ((_repetitionCount >= 2 || isFrustrated) && !counselorEscalated) {
      counselorEscalated = true;
      return ChatMessage(
        id: _id(),
        text: 'I can see this is quite confusing! 🧠 Career decisions are complex, and sometimes a brilliant AI sibling isn\'t enough.\n\nWould you like to speak with a **Certified Career Counselor**? They can review our chat and give you direct human guidance.',
        isUser: false,
        timestamp: DateTime.now(),
        messageType: MessageType.counselorEscalation,
      );
    }
    return null;
  }

  // ─── Memory Extraction ────────────────────────────────────────────────────

  void _extractMemory(String message) {
    final lower = message.toLowerCase();
    
    // Name regex
    final namePattern = RegExp(r'(?:i am|i''m|my name is|call me)\s+([A-Z][a-z]+)', caseSensitive: false);
    final nameMatch = namePattern.firstMatch(message);
    if (nameMatch != null && nameMatch.groupCount >= 1) {
      userName = nameMatch.group(1);
    }

    // Goal regex
    final goalPattern = RegExp(r'(?:i want to be a|goal is to become|become a|work as a)\s+([a-zA-Z\s]+)', caseSensitive: false);
    final goalMatch = goalPattern.firstMatch(message);
    if (goalMatch != null && goalMatch.groupCount >= 1) {
      userGoal = goalMatch.group(1)?.trim();
    }
  }

  Future<void> _saveMemory(String uid) async {
    if (userName == null && userGoal == null && interestTags.isEmpty) return;
    try {
      await FirebaseFirestore.instance.collection('memory').doc(uid).set({
        'name': userName,
        'goal': userGoal,
        'interests': interestTags,
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> loadMemory(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('memory').doc(uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        userName = data['name'] as String?;
        userGoal = data['goal'] as String?;
        if (data['interests'] != null) {
          final interests = (data['interests'] as List).cast<String>();
          for (final i in interests) {
             if (!interestTags.contains(i)) interestTags.add(i);
          }
        }
      }
    } catch (_) {}
  }

  // ─── Onboarding ───────────────────────────────────────────────────────────

  ChatMessage startSession() {
    onboardingStep = 1;
    final greeting = userName != null ? 'Hey ${userName}!' : 'Hey!';
    return ChatMessage(
      id: _id(),
      text: '👋 $greeting I\'m **PathwayIQ** — your brilliant older sibling who\'s done all the career research so you don\'t have to! 🎯\n\nLet\'s figure out your perfect path together. Quick 3 questions!\n\n**Q1 of 3:** Aap abhi kaunsi class/level mein ho?\n*(e.g. Class 10, Class 12 Science, Graduation 2nd Year)*',
      isUser: false,
      timestamp: DateTime.now(),
      messageType: MessageType.quickReplies,
      quickReplies: ['Class 10', 'Class 12 (Science)', 'Class 12 (Commerce/Arts)', 'Graduation (any year)'],
    );
  }

  ChatMessage _handleOnboarding(String msg) {
    if (onboardingStep == 1) {
      studentClass = msg.trim();
      _tagInterests('level:${msg.trim()}');
      onboardingStep = 2;
      return _askQ2();
    } else if (onboardingStep == 2) {
      favSubject = msg.trim();
      _tagInterests('subject:${msg.trim()}');
      onboardingStep = 3;
      return _askQ3();
    } else if (onboardingStep == 3) {
      curiosity = msg.trim();
      _tagInterests('curiosity:${msg.trim()}');
      onboardingStep = 4;
      currentPhase = 'recommend';
      return _generateRecommendations();
    }
    return _askQ1();
  }

  ChatMessage _askQ1() {
    onboardingStep = 1;
    return ChatMessage(
      id: _id(),
      text: '**Q1 of 3:** Aap abhi kaunsi class/level mein ho?',
      isUser: false,
      timestamp: DateTime.now(),
      messageType: MessageType.quickReplies,
      quickReplies: ['Class 10', 'Class 12 (Science)', 'Class 12 (Commerce/Arts)', 'Graduation (any year)'],
    );
  }

  ChatMessage _askQ2() {
    return ChatMessage(
      id: _id(),
      text: '✅ Got it, **$studentClass**!\n\n**Q2 of 3:** Kaunsa subject genuinely enjoy karte ho? (Not because it\'s useful — because it actually excites you 🔥)',
      isUser: false,
      timestamp: DateTime.now(),
      messageType: MessageType.quickReplies,
      quickReplies: ['Maths', 'Biology', 'Physics', 'History/Geography', 'Computers', 'Art/Music', 'Economics'],
    );
  }

  ChatMessage _askQ3() {
    return ChatMessage(
      id: _id(),
      text: '🎯 **$favSubject** — solid choice!\n\n**Q3 of 3 (the most important one):** School ke bahar, aap kis cheez ke baare mein curious ho?\n*(Anything — space, gaming, startups, cooking, sports, human psychology — kuch bhi!)*',
      isUser: false,
      timestamp: DateTime.now(),
    );
  }

  // ─── Career Recommendations ────────────────────────────────────────────────

  ChatMessage _generateRecommendations() {
    recommendedTracks = _buildTracks(favSubject ?? '', curiosity ?? '', studentClass ?? '');
    return ChatMessage(
      id: _id(),
      text: '🚀 Based on your love of **$favSubject** and curiosity about **$curiosity**, here are **3 parallel career paths** I\'ve mapped for you!\n\nTap "Tell me more" on any card to get:\n• 💰 Salary range · 🏛 Top 5 govt colleges · 📚 2 free courses · 👤 Alumni story',
      isUser: false,
      timestamp: DateTime.now(),
      messageType: MessageType.careerTracks,
      careerTracks: recommendedTracks,
    );
  }

  Future<ChatMessage> _handleRecommend(String msg) async {
    final lower = msg.toLowerCase();
    // Check if user picked a track
    if (recommendedTracks != null) {
      for (final track in recommendedTracks!) {
        if (lower.contains(track.name.toLowerCase()) ||
            lower.contains(track.id.toLowerCase())) {
          selectedTrack = track;
          currentPhase = 'skillgap';
          return _deepDiveResponse(track);
        }
      }
    }
    // Freeform question in recommend phase
    return await _handleFreeform(msg);
  }

  ChatMessage _deepDiveResponse(CareerTrack track) {
    return ChatMessage(
      id: _id(),
      text: '🎯 Great choice — **${track.name}** ${track.emoji}\n\n'
          '**About this path:** ${track.description}\n\n'
          '💰 **Salary Range (India):** ${track.salaryRange}\n\n'
          '🏛 **Top 5 Government Institutions:**\n'
          '${track.topInstitutions.map((i) => '• **${i.name}** (${i.city}) — ${i.admissionCriteria}').join('\n')}\n\n'
          '📚 **2 Free Courses to Start Now:**\n'
          '${track.freeCourses.map((c) => '• ${c.name} — ${c.platform}').join('\n')}\n\n'
          '👤 **Alumni Story:**\n${track.alumniStory}\n\n'
          '---\n**Now let\'s do a Skill Gap Check!** Tell me — what do you already know about ${track.name}?',
      isUser: false,
      timestamp: DateTime.now(),
    );
  }

  // ─── Skill Gap ─────────────────────────────────────────────────────────────

  ChatMessage _handleSkillGap(String msg) {
    currentPhase = 'freeform';
    final track = selectedTrack;
    if (track == null) return _freeformFallback();

    final lower = msg.toLowerCase();
    final knowsNothing = lower.contains('nothing') || lower.contains('kuch nahi') ||
        lower.contains('no idea') || lower.contains('zero') || lower.contains('beginner');
    final knowsSomething = lower.contains('little') || lower.contains('thoda') || lower.contains('basic');

    String have;
    List<String> youHave;
    List<String> youNeed;

    if (knowsNothing) {
      youHave = ['Curiosity & motivation (that\'s the hardest thing to teach! ✅)'];
      youNeed = _getRequiredSkills(track.id);
      have = 'No worries — literally everyone starts from zero.';
    } else if (knowsSomething) {
      youHave = ['Basic awareness', 'Early interest — very valuable'];
      youNeed = _getRequiredSkills(track.id).skip(1).toList();
      have = 'You\'re already ahead of most people your age!';
    } else {
      youHave = ['Some domain knowledge (great start!)', 'Self-awareness'];
      youNeed = _getRequiredSkills(track.id).skip(2).toList();
      have = 'You\'re in a solid position to accelerate fast!';
    }

    return ChatMessage(
      id: _id(),
      text: '🔍 **Skill Gap Check — ${track.name}**\n\n'
          '$have\n\n'
          '✅ **You already have:**\n${youHave.map((s) => '• $s').join('\n')}\n\n'
          '📌 **You need to build:**\n${youNeed.map((s) => '• $s').join('\n')}\n\n'
          '💡 **Pro Tip:** Focus on the first 2 items for the next 3 months — the rest follows naturally.\n\n'
          'Want to see your **"Alternate You" simulation** — what your day at 28 looks like on this path vs. another? Type *"Show me alternate you"* 🔮',
      isUser: false,
      timestamp: DateTime.now(),
      messageType: MessageType.skillGap,
      skillGapResult: SkillGapResult(
        youHave: youHave,
        youNeed: youNeed,
        encouragement: have,
      ),
    );
  }

  // ─── Alternate You ─────────────────────────────────────────────────────────

  ChatMessage _generateAlternateYou() {
    final track = selectedTrack ?? (recommendedTracks?.isNotEmpty == true ? recommendedTracks!.first : null);
    final trackB = (recommendedTracks?.length ?? 0) > 1 ? recommendedTracks![1] : null;

    final nameA = track?.name ?? 'Path A';
    final nameB = trackB?.name ?? 'Path B';

    return ChatMessage(
      id: _id(),
      text: '🔮 **Alternate You Simulation — Age 28**\n\n'
          '**If you chose: $nameA ${track?.emoji ?? ''}**\n'
          '${track?.alternateYouDay ?? _defaultDayA(nameA)}\n\n'
          '━━━━━━━━━━━━━━━━━━━━\n\n'
          '**If you chose: $nameB ${trackB?.emoji ?? ''}**\n'
          '${trackB?.alternateYouDay ?? _defaultDayB(nameB)}\n\n'
          '---\n💭 Neither path is "better" — they\'re both real futures. The question is: **which morning do YOU want to wake up to?**\n\n'
          'Ready for your **6-month action roadmap**? Type *"Give me my roadmap"* 🗺',
      isUser: false,
      timestamp: DateTime.now(),
    );
  }

  String _defaultDayA(String name) =>
      '7am: Check project dashboard before standup. Working on a solution that impacts 50k users. Evening: Attend a meetup, connect with peers in your city.';

  String _defaultDayB(String name) =>
      '8am: Morning review of reports/research. Deep work session until noon. Afternoon: Client/team presentation. Feeling in control of your expertise.';

  // ─── Roadmap ───────────────────────────────────────────────────────────────

  ChatMessage _generateRoadmap() {
    final track = selectedTrack ?? (recommendedTracks?.isNotEmpty == true ? recommendedTracks!.first : null);
    final milestones = _buildRoadmap(track?.id ?? 'general', favSubject ?? '', studentClass ?? '');
    currentPhase = 'freeform';
    return ChatMessage(
      id: _id(),
      text: '🗺 **Your 6-Month Career Roadmap${track != null ? ' — ${track.name}' : ''}**\n\n'
          'Here\'s exactly what to do, month by month 👇',
      isUser: false,
      timestamp: DateTime.now(),
      messageType: MessageType.roadmapCard,
      roadmapMilestones: milestones,
    );
  }

  // ─── Freeform Q&A ──────────────────────────────────────────────────────────

  Future<ChatMessage> _handleFreeform(String userMessage) async {
    final isInterview = currentPhase == 'interview';
    
    final advisorPrompt = """
You are PathwayIQ, a warm, empathetic, and highly intelligent career and education advisor for Indian students.
Your personality: "Brilliant older sibling" — helpful, encouraging, and never judgmental.

Student Profile:
- Class/Level: ${studentClass ?? 'Not specified'}
- Favorite Subject: ${favSubject ?? 'Not specified'}
- Curiosity: ${curiosity ?? 'Not specified'}
- Current Phase: $currentPhase
- Selected Career Path: ${selectedTrack?.name ?? 'None selected yet'}
- Interest Tags: ${interestTags.join(', ')}

Guidelines:
1. Speak naturally in English. If the user uses Hindi or Hinglish, respond in a mix of Hindi/English (Hinglish).
2. Use markdown for emphasis (bolding key terms).
3. If they ask about careers, always keep their interests in mind.
4. If they ask for a roadmap or "alternate you", mention they can just type "roadmap" or "alternate you" to see the rich visual cards.
""";

    final interviewPrompt = """
You are a Senior Technical Recruiter at a top Indian company (like Google India, TCS Research, or a high-growth startup).
The user is a student practicing for an interview for the role of: ${selectedTrack?.name ?? 'General Professional'}.

Your Personality: Professional, sharp, but encouraging. 
Your Goal: Conduct a realistic mock interview. 
- Ask ONE question at a time.
- Start by introducing yourself and asking the user to introduce themselves.
- Provide brief, constructive feedback after each of their answers before asking the next question.
- Keep the difficulty appropriate for their Class/Level: ${studentClass ?? 'Class 12 student'}.
- Use Hinglish if appropriate to make it feel like a real Indian office culture.
""";

    try {
      final messages = [
        {'role': 'system', 'content': isInterview ? interviewPrompt : advisorPrompt},
        ..._history,
        {'role': 'user', 'content': userMessage},
      ];

      final aiResponse = await _aiService.getChatCompletion(messages);
      _history.add({'role': 'assistant', 'content': aiResponse});

      return ChatMessage(
        id: _id(),
        text: aiResponse,
        isUser: false,
        timestamp: DateTime.now(),
        messageType: MessageType.text,
      );
    } catch (e) {
      final fallback = _getDomainFallback(userMessage);
      _history.add({'role': 'assistant', 'content': fallback});
      return ChatMessage(
        id: _id(),
        text: fallback,
        isUser: false,
        timestamp: DateTime.now(),
        messageType: MessageType.text,
      );
    }
  }

  Stream<String> streamFreeform(String userMessage) async* {
    final isInterview = currentPhase == 'interview';
    
    // Updated prompt to include suggested follow-up questions
    final advisorPrompt = """
You are PathwayIQ, a warm, empathetic, and highly intelligent career and education advisor for Indian students.
Your personality: "Brilliant older sibling" — helpful, encouraging, and never judgmental.

Student Profile:
- Class/Level: ${studentClass ?? 'Not specified'}
- Favorite Subject: ${favSubject ?? 'Not specified'}
- Curiosity: ${curiosity ?? 'Not specified'}
- Current Phase: $currentPhase
- Selected Career Path: ${selectedTrack?.name ?? 'None selected yet'}
- Interest Tags: ${interestTags.join(', ')}

Guidelines:
1. Speak naturally in English. If the user uses Hindi or Hinglish, respond in a mix of Hindi/English (Hinglish).
2. Use markdown for emphasis (bolding key terms).
3. If they ask about careers, always keep their interests in mind.
4. **SUGGESTED QUESTIONS**: At the very end of your response, provide exactly 3 suggested follow-up questions for the student.
   FORMAT: Use the tag [SUGGESTIONS] followed by questions separated by | (e.g., [SUGGESTIONS] How do I apply? | What is the salary? | Best colleges?).
""";

    final interviewPrompt = """
You are a Senior Technical Recruiter at a top Indian company. 
Conduct a realistic mock interview for: ${selectedTrack?.name ?? 'General Professional'}.
Same suggestion format applies: [SUGGESTIONS] question1 | question2 | question3
""";

    final messages = [
      {'role': 'system', 'content': isInterview ? interviewPrompt : advisorPrompt},
      ..._history,
      {'role': 'user', 'content': userMessage},
    ];

    try {
      String fullResponse = "";
      await for (final chunk in _aiService.streamChatCompletion(messages)) {
        fullResponse += chunk;
        yield chunk;
      }
      // Add to history once complete
      _history.add({'role': 'assistant', 'content': fullResponse});
    } catch (e) {
      final fallback = _getDomainFallback(userMessage);
      _history.add({'role': 'assistant', 'content': fallback});
      yield fallback;
    }
  }

  ChatMessage _freeformFallback() {
    return _msg('🤔 That\'s an interesting question! Here are some things I can help you with:\n\n'
        '• Type a career name (e.g. "data science", "medicine", "law")\n'
        '• Ask about salaries, entrance exams, or colleges\n'
        '• Type **"roadmap"** for your personal 6-month plan\n'
        '• Type **"alternate you"** for path comparison\n'
        '• Type **"restart"** to redo the career quiz\n\n'
        'So bolo — kya jaanna chahte ho? 😊');
  }

  // ─── Career Track Builder ──────────────────────────────────────────────────

  List<CareerTrack> _buildTracks(String subject, String curiosity, String level) {
    return CareerData.getInitialRecommendations(subject, curiosity);
  }

  List<CareerTrack> _generalTracks(String curiosity) => CareerData.getInitialRecommendations('', curiosity);

  // ─── Roadmap Builder ───────────────────────────────────────────────────────

  List<RoadmapMilestone> _buildRoadmap(String trackId, String subject, String level) {
    final isClass10 = level.contains('10');
    if (isClass10) {
      return [
        RoadmapMilestone(month: 'Month 1–2', task: 'Research 3 stream options (PCM/PCB/Commerce/Arts)', why: 'Informed Class 11 stream choice is the most important decision right now'),
        RoadmapMilestone(month: 'Month 2', task: 'Score well in Class 10 Boards — build your foundation', why: 'Percentage matters for college admission benchmarks'),
        RoadmapMilestone(month: 'Month 3', task: 'Take 2 free aptitude tests online (Career360, ShikshaFinder)', why: 'Validate your self-assessment with data'),
        RoadmapMilestone(month: 'Month 4', task: 'Start one free online mini-course in your interest area', why: 'Real exposure beats textbook theory every time'),
        RoadmapMilestone(month: 'Month 5', task: 'Shadow/interview one professional in your target field', why: 'A 30-min conversation saves you years of wrong decisions'),
        RoadmapMilestone(month: 'Month 6', task: 'Finalize Class 11 stream with this new clarity', why: 'You\'re now making a data-driven and experience-backed decision'),
      ];
    }
    return _buildTrackRoadmap(trackId);
  }

  List<RoadmapMilestone> _buildTrackRoadmap(String trackId) {
    switch (trackId) {
      case 'software_engineering':
      case 'ai_ml_engineer':
      case 'tech_entrepreneur':
        return [
          RoadmapMilestone(month: 'Month 1', task: 'Complete CS50 Week 0–4 (C, Python basics)', why: 'Harvard\'s free course is the best foundation anywhere'),
          RoadmapMilestone(month: 'Month 2', task: 'Solve 30 LeetCode Easy problems', why: 'Builds algorithmic thinking — essential for any tech interview'),
          RoadmapMilestone(month: 'Month 3', task: 'Build one small personal project (any idea)', why: 'Projects > certificates on your resume'),
          RoadmapMilestone(month: 'Month 4', task: 'Create GitHub profile & push 3 projects', why: 'Your GitHub is your real resume in tech'),
          RoadmapMilestone(month: 'Month 5', task: 'Apply to 5 internships (internshala.com)', why: 'Real work experience is a multiplier for everything else'),
          RoadmapMilestone(month: 'Month 6', task: 'Review your progress, update LinkedIn, set next 6-month goal', why: 'Reflection and recalibration is how professionals grow'),
        ];
      case 'doctor_mbbs':
      case 'biotech_researcher':
      case 'health_tech':
        return [
          RoadmapMilestone(month: 'Month 1', task: 'Complete NCERT Biology Class 11 (full revision)', why: 'NEET Biology = 360 marks. It\'s non-negotiable'),
          RoadmapMilestone(month: 'Month 2', task: 'Complete NCERT Chemistry (Organic focus)', why: 'Most students lose marks here — be different'),
          RoadmapMilestone(month: 'Month 3', task: 'Attempt 2 full-length NEET mocks + analyze errors', why: 'Test practice is more valuable than passive reading'),
          RoadmapMilestone(month: 'Month 4', task: 'Revise Physics — focus on numerical problems', why: 'Physics is often the differentiator in NEET final scores'),
          RoadmapMilestone(month: 'Month 5', task: 'Daily 1 chapter revision + 50 MCQs', why: 'Spaced repetition = long-term memory'),
          RoadmapMilestone(month: 'Month 6', task: 'Full 300-question mock NEET + apply for Aakash/Allan scholarship tests', why: 'Measure real readiness, secure free coaching if eligible'),
        ];
      case 'civil_services':
      case 'journalism_media':
      case 'ux_design':
        return [
          RoadmapMilestone(month: 'Month 1', task: 'Read "India After Gandhi" + NCERT History (Class 6–12)', why: 'Foundation of general knowledge for UPSC and awareness-based careers'),
          RoadmapMilestone(month: 'Month 2', task: 'Start reading one quality newspaper daily (The Hindu / Indian Express)', why: 'Current affairs = 30% of UPSC Prelims'),
          RoadmapMilestone(month: 'Month 3', task: 'Attempt UPSC Prelims practice papers (free on Drishti IAS)', why: 'You need 1–2 years of prep, but starting with mocks shows the gap early'),
          RoadmapMilestone(month: 'Month 4', task: 'Join a local essay-writing or debate group', why: 'Communication and structured thinking are core civil servant skills'),
          RoadmapMilestone(month: 'Month 5', task: 'Volunteer with an NGO or local government initiative', why: 'Real-world exposure makes your UPSC interview authentic'),
          RoadmapMilestone(month: 'Month 6', task: 'Shortlist your optional subject for UPSC Mains', why: 'The optional subject significantly determines your final rank'),
        ];
      default:
        return [
          RoadmapMilestone(month: 'Month 1', task: 'Deep-dive: read 3 books or articles about your chosen field', why: 'Build domain knowledge before any other step'),
          RoadmapMilestone(month: 'Month 2', task: 'Enroll in one free online course (Coursera, NPTEL, edX)', why: 'Structured learning accelerates understanding'),
          RoadmapMilestone(month: 'Month 3', task: 'Connect with 3 professionals in this field on LinkedIn', why: 'Network is net worth — info interviews open unexpected doors'),
          RoadmapMilestone(month: 'Month 4', task: 'Complete one project, assignment, or experiment to showcase', why: 'Doing > watching. This becomes your first portfolio item'),
          RoadmapMilestone(month: 'Month 5', task: 'Apply for internship, volunteering, or shadowing opportunity', why: 'Real experience accelerates career readiness by 10x'),
          RoadmapMilestone(month: 'Month 6', task: 'Review, share your roadmap with a mentor, and set next milestone', why: 'Accountability and feedback loops separate achievers from dreamers'),
        ];
    }
  }

  // ─── Skill Lists ───────────────────────────────────────────────────────────

  List<String> _getRequiredSkills(String trackId) {
    switch (trackId) {
      case 'software_engineering':
        return ['Python or Java basics', 'Data Structures & Algorithms', 'Version control (Git)', 'Problem-solving mindset', 'System design fundamentals'];
      case 'ai_ml_engineer':
        return ['Linear Algebra + Statistics', 'Python (NumPy, Pandas)', 'ML concepts (supervised/unsupervised)', 'Model evaluation metrics', 'Deep learning frameworks (TensorFlow/PyTorch)'];
      case 'doctor_mbbs':
        return ['NCERT Biology mastery', 'Organic Chemistry', 'Physics (Mechanics + Nuclear)', 'NEET MCQ practice habit', 'Time management under pressure'];
      case 'civil_services':
        return ['Current affairs awareness', 'NCERT History + Geography', 'Indian Polity (Lakshmikanth)', 'Essay writing skills', 'Answer writing practice (UPSC Mains style)'];
      case 'chartered_accountant':
        return ['Accounting Standards', 'Auditing fundamentals', 'Tax law basics', 'Excel/Tally', 'Analytical & numerical thinking'];
      default:
        return ['Domain knowledge (books, articles)', 'Communication skills', 'Basic digital literacy', 'Networking and outreach', 'Self-discipline & consistency'];
    }
  }

  // ─── Utilities ─────────────────────────────────────────────────────────────

  void _tagInterests(String msg) {
    final tags = ['tech', 'medical', 'law', 'design', 'science', 'business', 'art', 'space', 'sports', 'music', 'farming', 'environment', 'government', 'education'];
    for (final tag in tags) {
      if (msg.toLowerCase().contains(tag) && !interestTags.contains(tag)) {
        interestTags.add(tag);
      }
    }
  }

  bool _containsHindi(String text) {
    final hindiWords = ['mujhe', 'kya', 'kaise', 'kaisa', 'nahi', 'haan', 'banna', 'chahta', 'chahti', 'mera', 'meri', 'kitna', 'matlab', 'thoda', 'zyada', 'bahut', 'accha', 'shukriya'];
    final lower = text.toLowerCase();
    return hindiWords.any((w) => lower.contains(w));
  }

  void _resetSession() {
    onboardingStep = 0;
    studentClass = null;
    favSubject = null;
    curiosity = null;
    currentPhase = 'onboarding';
    recommendedTracks = null;
    selectedTrack = null;
    interestTags.clear();
  }

  ChatMessage _msg(String text, {MessageType type = MessageType.text, List<String>? quickReplies}) {
    return ChatMessage(
      id: _id(),
      text: text,
      isUser: false,
      timestamp: DateTime.now(),
      messageType: quickReplies != null ? MessageType.quickReplies : type,
      quickReplies: quickReplies,
    );
  }

  String _id() => DateTime.now().microsecondsSinceEpoch.toString();

  // ─── Domain-Specific Fallback Responses ──────────────────────────────────

  static const List<String> _engineeringFallbacks = [
    '🔧 **Engineering Insight:** India produces over 1.5 million engineers every year, but only the top 20% land high-paying roles. The key differentiator? **Projects and internships** — not just marks. Start building something small today, whether it\'s a website, a robot, or a simple app. Recruiters at companies like TCS, Infosys, and even Google India look for hands-on experience over textbook knowledge.\n\nTry asking me about **specific branches** like CS, Mechanical, or Civil — I can break down the scope, salary, and top colleges for each!',
    '💻 **Top Engineering Branches in 2026:** Based on placement data across IITs and NITs, here are the highest-demand branches right now:\n\n1. **Computer Science & AI/ML** — ₹12–50 LPA (highest demand)\n2. **Data Science & Analytics** — ₹8–35 LPA\n3. **Electronics & Communication** — ₹6–20 LPA\n4. **Mechanical (with Robotics)** — ₹5–18 LPA\n5. **Civil (with Smart Cities focus)** — ₹5–15 LPA\n\nThe best part? You don\'t need to decide everything right now. Most students pivot after 2nd year based on their interests. **Focus on fundamentals first** — DSA, mathematics, and one programming language.',
    '🏛 **Government Engineering Colleges — The Smart Strategy:** If your JEE Main rank is between 5,000–50,000, you have excellent options beyond just IITs:\n\n• **NITs** (31 across India) — great placements, ₹1.5L/year fees\n• **IIITs** (25 institutes) — focused on IT/CS, excellent ROI\n• **BITS Pilani** — BITSAT score-based, no JEE needed\n• **DTU / NSUT Delhi** — rival NIT placements\n\n**Pro tip:** Don\'t just chase brand names. Check the **median placement package** and **industry connections** of each college. A Tier-2 college with strong alumni network can beat a Tier-1 with weak placements.',
    '📚 **Free Resources to Start Your Engineering Prep Today:**\n\n• **JEE Mains:** Unacademy Atoms (YouTube, free), Vedantu JEE (free tier)\n• **Coding:** CS50 by Harvard (edX, free), freeCodeCamp\n• **Competitive Programming:** Codeforces, LeetCode (free tier)\n• **Projects:** Build a portfolio on GitHub — even a calculator app counts!\n• **NPTEL Courses:** Free courses from IIT professors with certificates\n\nThe students who crack top companies don\'t just study — they **build, break, and rebuild**. Start with 30 minutes of coding daily. Consistency beats intensity every time. 🚀',
    '🤝 **Career Comparison — Engineering Paths:**\n\n**Software Engineer vs Product Manager:**\n• SWE: Code-heavy, ₹8–40 LPA, remote-friendly\n• PM: Strategy + user focus, ₹10–35 LPA, people skills essential\n\n**Core Engineering vs IT:**\n• Core (Mech/Civil/Electrical): Stable govt jobs (GATE), slower growth\n• IT/CS: Fast growth, startup opportunities, global demand\n\n**Research vs Industry:**\n• Research: PhD path, ₹30–50k stipend, intellectual satisfaction\n• Industry: Immediate salary, faster career progression\n\nThere\'s no single "best" path — it depends on whether you love **building things**, **solving puzzles**, or **leading people**. What excites you most?',
  ];

  static const List<String> _medicalFallbacks = [
    '🩺 **Medical Career Overview:** Medicine in India is one of the most rewarding but also demanding paths. Here\'s what you need to know:\n\n• **MBBS Duration:** 5.5 years (including internship)\n• **Entry Exam:** NEET-UG (single national exam since 2016)\n• **Seats:** ~1,08,000 across India (govt + private)\n• **Govt College Fees:** ₹15,000–₹50,000/year\n• **Starting Salary (post MBBS):** ₹6–12 LPA\n• **Post MD/MS:** ₹20–80 LPA depending on specialization\n\nThe path is long, but **every senior doctor will tell you** — the moment you save your first life, everything becomes worth it. 🏥',
    '📊 **Top Medical Specializations by Demand & Salary (2026):**\n\n1. **Cardiology** — ₹25–80 LPA (highest demand in metros)\n2. **Orthopedics** — ₹20–60 LPA (sports medicine growing fast)\n3. **Dermatology** — ₹15–50 LPA (cosmetic + clinical)\n4. **Radiology** — ₹18–45 LPA (AI-assisted imaging is the future)\n5. **Pediatrics** — ₹12–35 LPA (always in demand)\n\n**Emerging fields:** Genomics, Telemedicine, and AI in Healthcare are creating entirely new career paths that combine medicine with technology. If you\'re interested in both bio and tech, **Health Tech** might be your sweet spot!',
    '🏛 **Top Government Medical Colleges in India:**\n\n1. **AIIMS New Delhi** — NEET rank under 50 (general)\n2. **JIPMER Puducherry** — NEET rank under 500\n3. **CMC Vellore** — NEET + separate entrance\n4. **Maulana Azad Medical College, Delhi** — NEET counselling\n5. **Lady Hardinge Medical College, Delhi** — NEET counselling\n6. **BHU IMS, Varanasi** — NEET + BHU counselling\n7. **Grant Medical College, Mumbai** — NEET state quota\n\n**Strategy tip:** Don\'t ignore state-level government colleges. Many offer **excellent clinical exposure** with fees under ₹25,000/year. Your NEET score + state domicile quota can get you a great seat even at a 50,000 rank.',
    '📚 **NEET Preparation Strategy — From Toppers:**\n\n• **NCERT is the Bible:** 90% of NEET questions come directly from NCERT Biology, Physics, and Chemistry\n• **Biology (360 marks):** Focus on Human Physiology, Genetics, and Ecology — these alone cover 40% of Bio marks\n• **Physics (180 marks):** Mechanics + Optics + Modern Physics — practice problems daily\n• **Chemistry (180 marks):** Organic Chemistry reactions + Inorganic NCERT tables\n\n**Daily Schedule (Class 11-12):**\n• 6 hours school + 4 hours focused study + 1 hour revision\n• Weekly full-length mock tests from December onwards\n• **Free resources:** Vedantu NEET (YouTube), Allen DLP modules\n\nRemember: **NEET rewards consistency, not last-minute cramming.** Start today! 🎯',
    '🔬 **Beyond MBBS — Alternative Medical Careers:**\n\nNot everyone needs to be a doctor to work in healthcare:\n\n• **BDS (Dentistry):** 5 years, NEET-based, ₹5–25 LPA\n• **BAMS/BHMS (Ayurveda/Homeopathy):** Growing demand in wellness\n• **B.Sc Nursing:** 4 years, huge global demand (UK, US, Gulf)\n• **Pharmacy (B.Pharm/D.Pharm):** Pharma industry worth ₹4 lakh crore\n• **Physiotherapy (BPT):** Sports medicine + rehab, ₹4–15 LPA\n• **Biomedical Engineering:** Medical devices + healthtech startups\n• **Public Health (MPH):** Policy + epidemiology, WHO/UNICEF careers\n\nEach of these has a **unique career trajectory** with less competition than MBBS. The healthcare ecosystem needs all of these professionals. Which one interests you?',
  ];

  String _getDomainFallback(String userMessage) {
    final lower = userMessage.toLowerCase();
    final random = Random();

    // Check if user's context is medical
    final isMedical = lower.contains('doctor') ||
        lower.contains('medical') ||
        lower.contains('mbbs') ||
        lower.contains('neet') ||
        lower.contains('medicine') ||
        lower.contains('hospital') ||
        lower.contains('bio') ||
        (favSubject != null && (favSubject!.toLowerCase().contains('bio') || favSubject!.toLowerCase().contains('medical'))) ||
        (selectedTrack != null && (selectedTrack!.id.contains('doctor') || selectedTrack!.id.contains('medical') || selectedTrack!.id.contains('biotech') || selectedTrack!.id.contains('health'))) ||
        interestTags.any((tag) => tag.contains('medical'));

    if (isMedical) {
      return _medicalFallbacks[random.nextInt(_medicalFallbacks.length)];
    }
    return _engineeringFallbacks[random.nextInt(_engineeringFallbacks.length)];
  }
}
