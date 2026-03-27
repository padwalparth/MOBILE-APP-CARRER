import 'package:ai_career_guide/features/bot/domain/entities/chat_message.dart';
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

  // New: Maintain conversation history for the LLM
  final List<Map<String, String>> _history = [];

  /// Entry point — call this for every user message.
  Future<ChatMessage> process(String userMessage, String uid) async {
    _tagInterests(userMessage);
    _extractMemory(userMessage);
    
    // Save to Firestore asynchronously
    if (userName != null || userGoal != null) {
      _saveMemory(uid);
    }
    
    _history.add({'role': 'user', 'content': userMessage});

    final lower = userMessage.toLowerCase().trim();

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
      return ChatMessage(
        id: _id(),
        text: "I'm having a little trouble connecting to my brain right now. 🧠 Could you try saying that again? (Error: ${e.toString()})",
        isUser: false,
        timestamp: DateTime.now(),
        messageType: MessageType.text,
      );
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
    final sub = subject.toLowerCase();
    final cur = curiosity.toLowerCase();

    // Tech/Maths path
    if (sub.contains('math') || sub.contains('physics') || sub.contains('comput')) {
      return _techTracks(cur);
    }
    // Bio/Medical path
    if (sub.contains('bio') || sub.contains('chemistry') || sub.contains('medical') || sub.contains('doctor')) {
      return _medicalTracks(cur);
    }
    // Commerce/Economics
    if (sub.contains('econ') || sub.contains('commerce') || sub.contains('account') || sub.contains('business')) {
      return _commerceTracks(cur);
    }
    // Arts/History
    if (sub.contains('hist') || sub.contains('geog') || sub.contains('art') || sub.contains('music') || sub.contains('litera')) {
      return _artsTracks(cur);
    }
    // Default: general
    return _generalTracks(cur);
  }

  List<CareerTrack> _techTracks(String curiosity) => [
    CareerTrack(
      id: 'software_engineering',
      name: 'Software Engineering',
      emoji: '💻',
      trackType: 'common',
      description: 'Build the apps and systems that power the world. High demand, great pay, remote-friendly.',
      salaryRange: '₹6–35 LPA (fresher to 5 years exp)',
      topInstitutions: [
        GovernmentInstitution(name: 'IIT Bombay', city: 'Mumbai', admissionCriteria: 'JEE Advanced top 2500 rank'),
        GovernmentInstitution(name: 'IIT Delhi', city: 'New Delhi', admissionCriteria: 'JEE Advanced top 1500 rank'),
        GovernmentInstitution(name: 'NIT Trichy', city: 'Tiruchirappalli', admissionCriteria: 'JEE Main top 5000 rank'),
        GovernmentInstitution(name: 'IIIT Hyderabad', city: 'Hyderabad', admissionCriteria: 'JEE Main / UGEE entrance'),
        GovernmentInstitution(name: 'BIT Mesra', city: 'Ranchi', admissionCriteria: 'JEE Main score + counselling'),
      ],
      freeCourses: [
        FreeCourse(name: 'CS50: Introduction to Computer Science', platform: 'Harvard / edX (free)', url: 'https://cs50.harvard.edu'),
        FreeCourse(name: 'Problem Solving in Python (NPTEL)', platform: 'SWAYAM / NPTEL', url: 'https://swayam.gov.in'),
      ],
      alumniStory: '**Priya, 28, SDE-2 at Zomato, Bangalore** — "I was a Maths nerd from Nagpur who had no idea what software engineers actually do. I joined NIT Nagpur, struggled through 1st year, then interned at a startup in 3rd year. Got a ₹18 LPA offer before final exams. Now I work on backend systems used by 5 crore people daily. The best part? I work from home twice a week." 🚀',
      alternateYouDay: '7:30am: Wake up, coffee. Check GitHub notifications — your PR got merged overnight. 9am: Standup with the team. Work on a feature that 2 million users will see. 1pm: Lunch, quick chess game online. 3pm: Code review + mentoring an intern. 6pm: Done. Evening walk. No overtime today. Salary: ₹24 LPA + ESOPs.',
    ),
    CareerTrack(
      id: 'ai_ml_engineer',
      name: 'AI/ML Engineer',
      emoji: '🤖',
      trackType: 'emerging',
      description: 'The hottest field of the decade. Build intelligent systems, generative AI, and data products.',
      salaryRange: '₹8–50 LPA (huge demand, limited supply)',
      topInstitutions: [
        GovernmentInstitution(name: 'IISc Bangalore', city: 'Bangalore', admissionCriteria: 'KVPY / JEE + GATE for PG'),
        GovernmentInstitution(name: 'IIT Madras', city: 'Chennai', admissionCriteria: 'JEE Advanced top 3000 rank'),
        GovernmentInstitution(name: 'IIIT Bangalore', city: 'Bangalore', admissionCriteria: 'KCET / Direct Admissions'),
        GovernmentInstitution(name: 'IIT Kharagpur', city: 'Kharagpur', admissionCriteria: 'JEE Advanced'),
        GovernmentInstitution(name: 'NIT Surathkal', city: 'Mangalore', admissionCriteria: 'JEE Main top 8000'),
      ],
      freeCourses: [
        FreeCourse(name: 'Machine Learning Specialization by Andrew Ng', platform: 'Coursera (audit free)', url: 'https://coursera.org/specializations/machine-learning-introduction'),
        FreeCourse(name: 'Fast.ai Practical Deep Learning', platform: 'fast.ai (completely free)', url: 'https://fast.ai'),
      ],
      alumniStory: '**Arjun, 27, ML Engineer at a Pune startup** — "I failed JEE twice. Joined a tier-2 college, spent 2 years on Kaggle and open-source. By graduation I had 3 real ML projects on GitHub. Got hired at ₹22 LPA. Now building an AI that predicts crop disease for farmers. More satisfying than any FAANG job." 🌾🤖',
      alternateYouDay: '9am: Review model performance metrics — your accuracy improved by 2% overnight! Team is excited. 11am: Experiment with a new architecture. 2pm: Present findings to product team. 5pm: Done. Enroll in a new paper reading group online. Salary: ₹28 LPA + equity.',
    ),
    CareerTrack(
      id: 'tech_entrepreneur',
      name: 'Tech Entrepreneur',
      emoji: '🚀',
      trackType: 'hybrid',
      description: 'Combine your technical + curiosity skills to build your own product/startup.',
      salaryRange: '₹0 – unlimited (high risk, high reward). Many founders exit at ₹1–50 Cr.',
      topInstitutions: [
        GovernmentInstitution(name: 'IIT Bombay (E-Cell)', city: 'Mumbai', admissionCriteria: 'JEE Advanced + startup ecosystem'),
        GovernmentInstitution(name: 'IIM Ahmedabad (CIIE)', city: 'Ahmedabad', admissionCriteria: 'CAT + startup incubation programs'),
        GovernmentInstitution(name: 'BITS Pilani', city: 'Pilani/Goa/Hyd', admissionCriteria: 'BITSAT score'),
        GovernmentInstitution(name: 'NIT Warangal', city: 'Warangal', admissionCriteria: 'JEE Main'),
        GovernmentInstitution(name: 'IIT Kharagpur (STEP)', city: 'Kharagpur', admissionCriteria: 'JEE Advanced + STEP incubator'),
      ],
      freeCourses: [
        FreeCourse(name: 'How to Start a Startup by Sam Altman', platform: 'Y Combinator (YouTube, free)', url: 'https://youtube.com/ycombinator'),
        FreeCourse(name: 'Entrepreneurship in Emerging Economies (MIT)', platform: 'edX (audit free)', url: 'https://www.edx.org'),
      ],
      alumniStory: '**Sneha, 27, Founder, EdTech startup, Jaipur** — "I studied CS at NIT Jaipur but always wanted to build things. In 3rd year I launched a tutoring app for Class 10 students — 200 users in month 1. Dropped my final-semester job offer, went full-time. Now have 40k users and raised ₹1.2 Cr seed. Hardest but most alive I\'ve ever felt." 💡',
      alternateYouDay: '7am: Check app metrics, user reviews. 8:30am: Team standup — 6 people who believe in your vision. 11am: Investor call (went well!). 2pm: User feedback session — a student from Bihar says your app helped them clear NEET. You tear up a little. 7pm: Finally head home. Not always glamorous, but always meaningful.',
    ),
  ];

  List<CareerTrack> _medicalTracks(String curiosity) => [
    CareerTrack(
      id: 'doctor_mbbs',
      name: 'Doctor (MBBS + MD)',
      emoji: '🩺',
      trackType: 'common',
      description: 'The most respected profession in India. Long path, but deeply fulfilling. Requires NEET-UG.',
      salaryRange: '₹6–12 LPA (MBBS fresher) → ₹20–80 LPA (post MD/MS specialization)',
      topInstitutions: [
        GovernmentInstitution(name: 'AIIMS New Delhi', city: 'New Delhi', admissionCriteria: 'NEET-UG top 50 rank (OC)'),
        GovernmentInstitution(name: 'JIPMER Puducherry', city: 'Puducherry', admissionCriteria: 'NEET-UG top 500 rank'),
        GovernmentInstitution(name: 'BHU (IMS)', city: 'Varanasi', admissionCriteria: 'NEET-UG + BHU counselling'),
        GovernmentInstitution(name: 'Lady Hardinge Medical College', city: 'New Delhi', admissionCriteria: 'NEET-UG MCC counselling'),
        GovernmentInstitution(name: 'Maulana Azad Medical College', city: 'New Delhi', admissionCriteria: 'NEET-UG MCC counselling'),
      ],
      freeCourses: [
        FreeCourse(name: 'NEET Biology Masterclass', platform: 'Vedantu (YouTube, free)', url: 'https://youtube.com/@VedantuBiology'),
        FreeCourse(name: 'NCERT Exemplar Solutions', platform: 'NCERT Official (free)', url: 'https://ncert.nic.in'),
      ],
      alumniStory: '**Dr. Rahul, 28, Resident Doctor (Pediatrics), AIIMS Bhopal** — "I\'m from a small town in MP. Failed NEET in my first attempt. My parents thought I should try something else. I didn\'t. Second attempt — AIR 312. Now completing my MD. The day a 3-year-old patient recovered under my care, I knew every late night was worth it." 🏥',
      alternateYouDay: '6am: Morning ward rounds. 8am: OPD — 30 patients by noon. 2pm: A complex case that requires research. 5pm: Post-duty, reading a new paper on pediatric nutrition. 7pm: Home. Tired but fulfilled. Salary as senior resident: ₹1.2L/month + government accommodation.',
    ),
    CareerTrack(
      id: 'biotech_researcher',
      name: 'Biotech / Research Scientist',
      emoji: '🧬',
      trackType: 'emerging',
      description: 'Work on medicines, GMO crops, gene therapy, or cancer research. India needs more scientists!',
      salaryRange: '₹5–18 LPA (govt) / ₹10–40 LPA (pharma/biotech industry)',
      topInstitutions: [
        GovernmentInstitution(name: 'IISc Bangalore', city: 'Bangalore', admissionCriteria: 'KVPY / IISER Aptitude Test'),
        GovernmentInstitution(name: 'IISER Pune', city: 'Pune', admissionCriteria: 'IISER Aptitude Test / JEE'),
        GovernmentInstitution(name: 'JNU (School of Life Sciences)', city: 'New Delhi', admissionCriteria: 'CUET + JNU entrance'),
        GovernmentInstitution(name: 'Banaras Hindu University', city: 'Varanasi', admissionCriteria: 'CUET + BHU entrance'),
        GovernmentInstitution(name: 'University of Hyderabad', city: 'Hyderabad', admissionCriteria: 'CUET'),
      ],
      freeCourses: [
        FreeCourse(name: 'Introduction to Biology (MIT OpenCourseWare)', platform: 'MIT OCW (free)', url: 'https://ocw.mit.edu/courses/7-01sc-fundamentals-of-biology-fall-2011/'),
        FreeCourse(name: 'Bioinformatics Specialization', platform: 'Coursera / UC San Diego (audit free)', url: 'https://coursera.org/specializations/bioinformatics'),
      ],
      alumniStory: '**Divya, 27, Research Associate, TIFR Mumbai** — "Everyone told me research doesn\'t pay. I ignored them. I joined IISER Kolkata, published 2 papers during my BS-MS. Got into TIFR for PhD with a stipend of ₹37,000/month + free accommodation. I study how gut bacteria affect brain health. It\'s the most fascinating puzzle I\'ve ever worked on." 🔬',
      alternateYouDay: '8am: Lab meeting — your experiment results are finally significant after 3 months! High-fives all around. 10am: Deep work — running PCR assays. 1pm: Lunch with labmates (your tribe). 3pm: Reading a new Nature paper that could change your research direction. 6pm: Done. Play badminton. Housing provided. Stipend: ₹37k + fellowship.',
    ),
    CareerTrack(
      id: 'health_tech',
      name: 'Health Tech Innovator',
      emoji: '🏥💻',
      trackType: 'hybrid',
      description: 'Combine biology + technology to build healthcare products, apps, and diagnostic tools.',
      salaryRange: '₹8–30 LPA (health-tech companies, MedTech startups)',
      topInstitutions: [
        GovernmentInstitution(name: 'IIT Bombay (Biomedical)', city: 'Mumbai', admissionCriteria: 'JEE Advanced'),
        GovernmentInstitution(name: 'IIT Delhi (Biomedical)', city: 'New Delhi', admissionCriteria: 'JEE Advanced'),
        GovernmentInstitution(name: 'AIIMS (B.Sc. courses)', city: 'Multi-city', admissionCriteria: 'NEET + AIIMS entrance'),
        GovernmentInstitution(name: 'Manipal Institute of Technology', city: 'Manipal', admissionCriteria: 'MET entrance / Direct admission'),
        GovernmentInstitution(name: 'SRM University', city: 'Chennai', admissionCriteria: 'SRMJEEE / JEE Main'),
      ],
      freeCourses: [
        FreeCourse(name: 'Health Informatics on FHIR (Johns Hopkins)', platform: 'Coursera (audit free)', url: 'https://coursera.org'),
        FreeCourse(name: 'AI for Medical Diagnosis', platform: 'deeplearning.ai (free audit)', url: 'https://deeplearning.ai'),
      ],
      alumniStory: '**Karan, 28, Product Manager at Practo, Bangalore** — "I studied Biomedical Engineering at IIT Delhi. Couldn\'t decide between medicine and tech. Health-tech was my answer. Now I design the doctor appointment system used by 10 million patients. I don\'t write code anymore but I speak both languages — doctor and engineer. That\'s my superpower." ⚡',
      alternateYouDay: '9am: Review user feedback from doctors on the new telemedicine feature. 11am: Sprint planning with engineering team. 2pm: Demo to hospital partners. 4pm: Strategy doc for the next quarter. 6pm: Wrap up. Gym. Salary: ₹22 LPA + health benefits. Making healthcare accessible — feels like meaningful work.',
    ),
  ];

  List<CareerTrack> _commerceTracks(String curiosity) => [
    CareerTrack(
      id: 'chartered_accountant',
      name: 'Chartered Accountant (CA)',
      emoji: '📊',
      trackType: 'common',
      description: 'One of India\'s most trusted professions. High demand, respected, and excellent pay after qualifying.',
      salaryRange: '₹7–25 LPA (fresher CA) + own practice potential',
      topInstitutions: [
        GovernmentInstitution(name: 'ICAI (Institute of Chartered Accountants)', city: 'Pan India', admissionCriteria: 'CA Foundation after Class 12'),
        GovernmentInstitution(name: 'SRCC (B.Com Hons)', city: 'New Delhi', admissionCriteria: 'CUET 95%+ score'),
        GovernmentInstitution(name: 'LSR (Lady Shri Ram)', city: 'New Delhi', admissionCriteria: 'CUET 95%+ score'),
        GovernmentInstitution(name: 'Christ University (B.Com)', city: 'Bangalore', admissionCriteria: 'Direct admission / entrance'),
        GovernmentInstitution(name: 'Narsee Monjee College', city: 'Mumbai', admissionCriteria: 'Merit / Entrance Test'),
      ],
      freeCourses: [
        FreeCourse(name: 'CA Foundation Free Course', platform: 'ICAI e-learning (free for students)', url: 'https://icai.org'),
        FreeCourse(name: 'Financial Accounting Basics', platform: 'NPTEL SWAYAM (free)', url: 'https://swayam.gov.in'),
      ],
      alumniStory: '**Meera, 27, CA at Deloitte, Mumbai** — "Commerce felt boring in school but CA changed my life. The 3-year articleship was tough — 80-hour weeks, minimal pay. But the day I cleared the Final exam, everything changed. Now managing ₹500 Cr audits. I have more financial intelligence than most MBAs I know." 💼',
      alternateYouDay: '9am: Review audit files with your team. 11am: Client meeting — a listed company\'s CFO values your opinion. 2pm: Technical research on new tax regulation. 5pm: Done, usually. Weekdays are structured. Tax season is intense. Salary: ₹12 LPA at Big4, ₹25 LPA in 4 years.',
    ),
    CareerTrack(
      id: 'product_manager',
      name: 'Product Manager (Tech)',
      emoji: '🎯',
      trackType: 'emerging',
      description: 'Sit at the intersection of business, tech, and users. Build products millions love.',
      salaryRange: '₹10–40 LPA (one of the highest-paid non-coding roles)',
      topInstitutions: [
        GovernmentInstitution(name: 'IIM Ahmedabad (MBA)', city: 'Ahmedabad', admissionCriteria: 'CAT 99%ile + WAT-PI'),
        GovernmentInstitution(name: 'IIM Bangalore (MBA)', city: 'Bangalore', admissionCriteria: 'CAT 98%ile + experience'),
        GovernmentInstitution(name: 'XLRI Jamshedpur (BM)', city: 'Jamshedpur', admissionCriteria: 'XAT 95%ile'),
        GovernmentInstitution(name: 'FMS Delhi (MBA)', city: 'New Delhi', admissionCriteria: 'CAT 98%ile + FMS PI'),
        GovernmentInstitution(name: 'MDI Gurgaon', city: 'Gurgaon', admissionCriteria: 'CAT 95%ile'),
      ],
      freeCourses: [
        FreeCourse(name: 'Product Management First Principles', platform: 'Reforge blog + Medium (free)', url: 'https://reforge.com/blog'),
        FreeCourse(name: 'How to Build a Startup (Steve Blank)', platform: 'Udacity (free)', url: 'https://udacity.com'),
      ],
      alumniStory: '**Vikram, 28, APM at Swiggy, Bangalore** — "I was a Commerce student who loved psychology and data. Did B.Com from SRCC, worked 2 years at a startup, then cracked CAT, got into IIM-L. Swiggy hired me before placement season ended. Now I own the \'Scheduled Delivery\' feature — used by 3 million users. Best accident of my life." 📱',
      alternateYouDay: '8am: Check user metrics — your feature\'s Day-7 retention is up 12%. Team celebration slack message. 10am: User research interviews (talking to actual customers — you love this). 1pm: Prioritization meeting. 3pm: Write PRD for next quarter feature. 5pm: Done. Startup dinners optional. Salary: ₹22 LPA + ESOPs.',
    ),
    CareerTrack(
      id: 'finance_analyst',
      name: 'Investment / Finance Analyst',
      emoji: '📈',
      trackType: 'hybrid',
      description: 'Combine business acumen with data to work in banking, VC, or corporate finance.',
      salaryRange: '₹6–35 LPA (IB & PE can hit ₹50 LPA+ at top firms)',
      topInstitutions: [
        GovernmentInstitution(name: 'IIM Calcutta (Finance)', city: 'Kolkata', admissionCriteria: 'CAT 99%ile'),
        GovernmentInstitution(name: 'NISM (BSE Institute)', city: 'Mumbai', admissionCriteria: 'Entrance + Direct'),
        GovernmentInstitution(name: 'JNU (MA Economics)', city: 'New Delhi', admissionCriteria: 'CUET + JNU entrance'),
        GovernmentInstitution(name: 'DSE (Delhi School of Economics)', city: 'New Delhi', admissionCriteria: 'Entrance + merit'),
        GovernmentInstitution(name: 'Madras School of Economics', city: 'Chennai', admissionCriteria: 'Entrance test'),
      ],
      freeCourses: [
        FreeCourse(name: 'Financial Markets by Robert Shiller (Yale)', platform: 'Coursera (audit free)', url: 'https://coursera.org/learn/financial-markets-global'),
        FreeCourse(name: 'CFA Level 1 Prep (free materials)', platform: 'CFA Institute (free readings)', url: 'https://cfainstitute.org'),
      ],
      alumniStory: '**Ananya, 27, Equity Research Analyst at ICICI Securities** — "I was obsessed with stock markets from Class 11. Did B.Com from SRCC, got CFA Level 1 in final year. Joined ICICI Securities straight out of college. Now I cover the pharma sector — write research reports that move stock prices. Power trip? Absolutely." 📊',
      alternateYouDay: '7am: Markets open — quick scan of overnight news affecting your coverage stocks. 9am: Model update on a company. 11am: Publish note to clients. 2pm: Conference call with company management. 5pm market close. 6pm: Done usually. Salary: ₹8 LPA fresher → ₹20 LPA in 3 years.',
    ),
  ];

  List<CareerTrack> _artsTracks(String curiosity) => [
    CareerTrack(
      id: 'civil_services',
      name: 'Civil Services (IAS/IPS/IFS)',
      emoji: '🏛',
      trackType: 'common',
      description: 'Lead India\'s administration. Immense power, respect, and the chance to change millions of lives.',
      salaryRange: '₹56,100–₹2,50,000/month (7th Pay Commission + perks worth ₹30–50 LPA equivalent)',
      topInstitutions: [
        GovernmentInstitution(name: 'UPSC (Union Public Service Commission)', city: 'Pan India', admissionCriteria: 'Graduation + 3-stage exam (Prelims, Mains, Interview)'),
        GovernmentInstitution(name: 'Delhi University (BA Hons)', city: 'New Delhi', admissionCriteria: 'CUET score'),
        GovernmentInstitution(name: 'Jawaharlal Nehru University', city: 'New Delhi', admissionCriteria: 'CUET + JNU entrance'),
        GovernmentInstitution(name: 'Hyderabad Central University', city: 'Hyderabad', admissionCriteria: 'CUET'),
        GovernmentInstitution(name: 'BHU (Social Sciences)', city: 'Varanasi', admissionCriteria: 'CUET + BHU counselling'),
      ],
      freeCourses: [
        FreeCourse(name: 'UPSC Prelims + Mains Free Content', platform: 'Drishti IAS YouTube (free)', url: 'https://youtube.com/@DrishtiIASChannel'),
        FreeCourse(name: 'Indian Polity & Governance (Lakshmikanth)', platform: 'NCERT + open library (free)', url: 'https://ncert.nic.in'),
      ],
      alumniStory: '**Aditya, 28, IAS Probationer, LBSNAA Mussoorie** — "I was from a middle-class family in Allahabad. No coaching, just NCERT books and YouTube. Failed twice. Third attempt — AIR 89. The day I received my appointment letter my father cried. I could too. Now I\'m learning to govern a district. Nothing compares to this responsibility." 🇮🇳',
      alternateYouDay: '6am: Morning PT at LBSNAA campus. 8am: Lectures on district administration and governance. 1pm: Case study discussions — real policy problems. 4pm: Field visits to nearby villages. 7pm: Study. Stipend: ₹45,000/month during training. After posting: Official bungalow, car, staff. Power to make real change.',
    ),
    CareerTrack(
      id: 'journalism_media',
      name: 'Journalism & Media',
      emoji: '📰',
      trackType: 'emerging',
      description: 'Tell India\'s stories. Digital media, investigative journalism, documentary filmmaking.',
      salaryRange: '₹3–20 LPA (mainstream); digital creators can earn ₹50L+ via YouTube/brand deals',
      topInstitutions: [
        GovernmentInstitution(name: 'IIMC (Indian Institute of Mass Communication)', city: 'New Delhi', admissionCriteria: 'Graduation + IIMC Entrance Exam'),
        GovernmentInstitution(name: 'AJK MCRC, Jamia Millia', city: 'New Delhi', admissionCriteria: 'Jamia Entrance Test'),
        GovernmentInstitution(name: 'Symbiosis Institute of Media & Comm.', city: 'Pune', admissionCriteria: 'SNAP score'),
        GovernmentInstitution(name: 'DU (Journalism BA Hons)', city: 'New Delhi', admissionCriteria: 'CUET score'),
        GovernmentInstitution(name: 'Mumbai University (BMM)', city: 'Mumbai', admissionCriteria: 'Class 12 merit'),
      ],
      freeCourses: [
        FreeCourse(name: 'Introduction to Journalism (Knight Centre)', platform: 'Coursera / Knight Centre (free)', url: 'https://knightcenter.utexas.edu'),
        FreeCourse(name: 'Digital Storytelling & Social Media', platform: 'Google News Initiative (free)', url: 'https://newsinitiative.withgoogle.com'),
      ],
      alumniStory: '**Shreya, 27, Investigative Reporter, The Wire** — "I did English Hons from Miranda House, delhi. Never fit the \'IT job\' mold. Interned at a digital news outlet in 2nd year. Published my first story — 200 shares. By graduation, I had a real byline. Now I cover corporate accountability stories. My work has led to two official inquiries. This is power." 🗣',
      alternateYouDay: '9am: Source call — someone is leaking documents on a corporate fraud case. 11am: Write 1000 words by noon. 2pm: Editor review. 4pm: Story published — goes viral on Twitter. 6pm: More source DMs coming in. It\'s chaotic, never boring, and completely addictive. Salary: ₹6 LPA. Impact: immeasurable.',
    ),
    CareerTrack(
      id: 'ux_design',
      name: 'UX/Design + Storytelling',
      emoji: '🎨',
      trackType: 'hybrid',
      description: 'Combine creative arts with human psychology to design products people love.',
      salaryRange: '₹5–25 LPA (UX designers at product companies)',
      topInstitutions: [
        GovernmentInstitution(name: 'NID Ahmedabad (B.Des)', city: 'Ahmedabad', admissionCriteria: 'NID Prelims + Studio Test'),
        GovernmentInstitution(name: 'IIT Bombay IDC (M.Des)', city: 'Mumbai', admissionCriteria: 'UCEED / CEED entrance'),
        GovernmentInstitution(name: 'NID Bangalore', city: 'Bangalore', admissionCriteria: 'NID Prelims + Mains'),
        GovernmentInstitution(name: 'NIFT Delhi (B.Des)', city: 'New Delhi', admissionCriteria: 'NIFT Entrance + Situation Test'),
        GovernmentInstitution(name: 'Srishti Manipal Institute', city: 'Bangalore', admissionCriteria: 'Portfolio + Interview'),
      ],
      freeCourses: [
        FreeCourse(name: 'Google UX Design Certificate', platform: 'Coursera (financial aid available = free)', url: 'https://coursera.org/professional-certificates/google-ux-design'),
        FreeCourse(name: 'Figma for Beginners', platform: 'Figma.com official (free)', url: 'https://figma.com/resources/learn-design/'),
      ],
      alumniStory: '**Nandini, 27, Senior UX Designer at MakeMyTrip** — "I was a History student who loved sketching and hated coding. Discovered UX design in my gap year. Did 3 internships, built a portfolio. Got my first job at ₹6 LPA in a startup. In 3 years, jumped to MakeMyTrip at ₹18 LPA. I design the experience 5 million travelers use every month. Art was never \'useless\'." 🎨',
      alternateYouDay: '9am: Review user research data from last week. 11am: Design wireframes in Figma — deep creative work. 1pm: Lunch with cross-functional team. 2pm: Usability testing session with 5 real users. 5pm: Iterate on designs based on feedback. 6pm: Done. Sketch personal projects in the evening. Salary: ₹18 LPA. Creative freedom: priceless.',
    ),
  ];

  List<CareerTrack> _generalTracks(String curiosity) => _techTracks(curiosity);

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
}
