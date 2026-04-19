import '../../domain/entities/resource_link.dart';
import '../models/milestone_model.dart';

class RoadmapDataSource {
  /// Main entry point for fetching a roadmap. Uses hardcoded data if available, 
  /// otherwise generates an AI roadmap with a logical fallback.
  Future<List<MilestoneModel>> getRoadmap(String careerPath, {String? grade}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final path = careerPath.toLowerCase().trim();

    // 1. Check Hardcoded Maps
    List<MilestoneModel>? baseRoadmap;
    if (path.contains('software') || path.contains('data science') || path.contains('tech')) {
      baseRoadmap = _softwareEngineerRoadmap;
    } else if (path.contains('pilot') || path.contains('mechanical')) {
      baseRoadmap = _mechanicalEngineerRoadmap;
    } else if (path.contains('design') || path.contains('creative') || path.contains('art')) {
      baseRoadmap = _creativeRoadmap;
    } else if (path.contains('doctor') || path.contains('medical') || path.contains('neet')) {
      baseRoadmap = _medicalRoadmap;
    }

    if (baseRoadmap != null) {
       if (grade != null) {
         final band = _gradeBand(grade);
         return baseRoadmap.where((m) => m.gradeTarget == null || m.gradeTarget == band).toList();
       }
       return baseRoadmap;
    }

    // 2. Dynamic Generation (Logical Fallback prioritized for stability)
    return _generateLogicalRoadmap(careerPath);
  }

  /// Generates a logical, high-quality roadmap for ANY career path
  /// without depending on an external AI API.
  Future<List<MilestoneModel>> _generateLogicalRoadmap(String career) async {
    final title = career.toUpperCase();
    
    return [
      MilestoneModel(
        id: 'dyn-${career.hashCode}-1',
        title: 'Core Foundations of $title',
        description: 'Research the history, current trends, and fundamental concepts of $career. Read at least 2 highly-rated books in this field.',
        status: 'locked',
        progress: 0.0,
        badgeId: 'badge_foundation',
        requiredSkills: ['$career Basics', 'Research', 'Market Awareness'],
        resourceLinks: [
           ResourceLink(title: 'What is $title? — Overview', url: 'https://en.wikipedia.org/wiki/${career.replaceAll(" ", "_")}', type: ResourceType.website),
           ResourceLink(title: 'Top Recommended Books', url: 'https://www.goodreads.com/search?q=${career.replaceAll(" ", "+")}', type: ResourceType.website),
        ],
      ),
      MilestoneModel(
        id: 'dyn-${career.hashCode}-2',
        title: 'Technical Skill Acquisition',
        description: 'Identity the top 3 tools or technologies used by professionals in $career and start a 30-day mastery challenge.',
        status: 'locked',
        progress: 0.0,
        badgeId: 'badge_skilled',
        requiredSkills: ['Tool Mastery', 'Persistence', 'Self-Learning'],
        resourceLinks: [
           ResourceLink(title: 'Learn $title — Courses', url: 'https://www.coursera.org/search?query=${career.replaceAll(" ", "%20")}', type: ResourceType.course),
        ],
      ),
      MilestoneModel(
        id: 'dyn-${career.hashCode}-3',
        title: 'Small Scale Project',
        description: 'Apply your learning by building a small project. For $career, this could be a case study, a prototype, or a volunteer task.',
        status: 'locked',
        progress: 0.0,
        badgeId: 'badge_builder',
        requiredSkills: ['Project Planning', 'Execution', 'Debugging'],
      ),
      MilestoneModel(
        id: 'dyn-${career.hashCode}-4',
        title: 'Professional Networking',
        description: 'Connect with 10 professionals in the $career field on LinkedIn. Ask for an informational interview to understand their day-to-day.',
        status: 'locked',
        progress: 0.0,
        badgeId: 'badge_networker',
        requiredSkills: ['LinkedIn', 'Communication', 'Outreach'],
      ),
      MilestoneModel(
        id: 'dyn-${career.hashCode}-5',
        title: 'Portfolio & Branding',
        description: 'Document your progress and projects. Create a LinkedIn profile or website highlighting your $career expertise.',
        status: 'locked',
        progress: 0.0,
        badgeId: 'badge_portfolio_ready',
        requiredSkills: ['Personal Branding', 'Storytelling', 'GitHub/Behance'],
      ),
      MilestoneModel(
        id: 'dyn-${career.hashCode}-6',
        title: 'Market Readiness & Internship',
        description: 'Apply for entry-level roles or internships in $career. Refine your resume based on feedback from professionals.',
        status: 'locked',
        progress: 0.1,
        badgeId: 'badge_job_ready',
        requiredSkills: ['Job Hunting', 'Interview Prep', 'Professionalism'],
      ),
    ];
  }

  /// Returns milestones filtered for the user's grade band
  Future<List<MilestoneModel>> getRoadmapByGrade(String careerPath, String grade) async {
    return await getRoadmap(careerPath, grade: grade);
  }

  /// Normalize any grade string ("9", "9th", "Grade 9", "class 9") into a band
  String _gradeBand(String grade) {
    final digits = RegExp(r'\d+').firstMatch(grade.trim())?.group(0);
    if (digits == null) return 'all';
    final num = int.tryParse(digits) ?? 0;
    if (num <= 10) return '9-10';
    return '11-12';
  }

  // ───────────────────────── SOFTWARE ENGINEERING ─────────────────────────

  final List<MilestoneModel> _softwareEngineerRoadmap = const [
    // Grade 9-10: Exploration
    MilestoneModel(
      id: 'se-1',
      title: 'Discover Programming',
      description: 'Start with Scratch or Python basics. Build your first mini-project — a calculator or a quiz game.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '9-10',
      badgeId: 'badge_first_code',
      requiredSkills: ['Logic', 'Scratch', 'Python Basics'],
      resourceLinks: [
        ResourceLink(title: 'CS50 Scratch — Harvard', url: 'https://cs50.harvard.edu/scratch/', type: ResourceType.course),
        ResourceLink(title: 'Python for Beginners — Mosh', url: 'https://www.youtube.com/watch?v=kqtD5dpn9C8', type: ResourceType.video),
        ResourceLink(title: 'Automate the Boring Stuff', url: 'https://automatetheboringstuff.com/', type: ResourceType.book),
      ],
    ),
    MilestoneModel(
      id: 'se-2',
      title: 'Maths Foundation',
      description: 'Strengthen algebra, geometry, and logical reasoning — the backbone of CS.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '9-10',
      badgeId: 'badge_math_brain',
      requiredSkills: ['Algebra', 'Geometry', 'Logical Reasoning'],
      resourceLinks: [
        ResourceLink(title: 'Khan Academy — Algebra', url: 'https://www.khanacademy.org/math/algebra', type: ResourceType.website),
        ResourceLink(title: 'Brilliant.org — Logic', url: 'https://brilliant.org/courses/logic/', type: ResourceType.course),
      ],
    ),
    MilestoneModel(
      id: 'se-3',
      title: 'Build a Web Page',
      description: 'Learn HTML & CSS to create your very first personal website.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '9-10',
      badgeId: 'badge_web_creator',
      requiredSkills: ['HTML', 'CSS', 'Web Basics'],
      resourceLinks: [
        ResourceLink(title: 'freeCodeCamp — Responsive Web Design', url: 'https://www.freecodecamp.org/learn/2022/responsive-web-design/', type: ResourceType.course),
        ResourceLink(title: 'HTML & CSS — Kevin Powell', url: 'https://www.youtube.com/kepowob', type: ResourceType.video),
      ],
    ),

    // Grade 11-12: Preparation
    MilestoneModel(
      id: 'se-4',
      title: 'Data Structures & Algorithms',
      description: 'Master arrays, linked lists, trees, sorting, and Big-O notation.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_algo_warrior',
      requiredSkills: ['Arrays', 'Linked Lists', 'Trees', 'Big O'],
      resourceLinks: [
        ResourceLink(title: 'NeetCode — DSA Roadmap', url: 'https://neetcode.io/roadmap', type: ResourceType.website),
        ResourceLink(title: 'Abdul Bari — Algorithms', url: 'https://www.youtube.com/watch?v=0IAPZzGSbME', type: ResourceType.video),
        ResourceLink(title: 'Grokking Algorithms', url: 'https://www.manning.com/books/grokking-algorithms', type: ResourceType.book),
      ],
    ),
    MilestoneModel(
      id: 'se-5',
      title: 'Full-Stack Development',
      description: 'Build complete web applications with React/Next.js and Node.js or Django.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_fullstack',
      requiredSkills: ['React', 'Node.js', 'REST APIs', 'Databases'],
      resourceLinks: [
        ResourceLink(title: 'The Odin Project', url: 'https://www.theodinproject.com/', type: ResourceType.course),
        ResourceLink(title: 'Fireship — 100 Seconds', url: 'https://www.youtube.com/@Fireship', type: ResourceType.video),
        ResourceLink(title: 'MDN Web Docs', url: 'https://developer.mozilla.org/', type: ResourceType.website),
      ],
    ),
    MilestoneModel(
      id: 'se-6',
      title: 'Entrance Exam Prep',
      description: 'Prepare for JEE/BITSAT/university entrance exams with a study plan.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_exam_ready',
      requiredSkills: ['Physics', 'Chemistry', 'Maths', 'Aptitude'],
      resourceLinks: [
        ResourceLink(title: 'Unacademy — JEE', url: 'https://unacademy.com/goal/jee-main-and-advanced/TMUVD', type: ResourceType.course),
        ResourceLink(title: 'PW — Physics Wallah', url: 'https://www.youtube.com/@PhysicsWallah', type: ResourceType.video),
      ],
    ),
    MilestoneModel(
      id: 'se-7',
      title: 'Open Source & Portfolio',
      description: 'Contribute to GitHub projects and build a professional portfolio site.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_open_source',
      requiredSkills: ['Git', 'GitHub', 'Open Source', 'Portfolio'],
      resourceLinks: [
        ResourceLink(title: 'GitHub — First Contributions', url: 'https://github.com/firstcontributions/first-contributions', type: ResourceType.website),
        ResourceLink(title: 'How to Contribute — freeCodeCamp', url: 'https://www.freecodecamp.org/news/how-to-contribute-to-open-source/', type: ResourceType.website),
      ],
    ),

    // Universal milestones (all grades)
    MilestoneModel(
      id: 'se-8',
      title: 'Participate in Hackathons',
      description: 'Join coding competitions and hackathons to sharpen problem-solving skills.',
      status: 'locked',
      progress: 0.0,
      badgeId: 'badge_hackathon',
      requiredSkills: ['Teamwork', 'Problem Solving', 'Pitching'],
      resourceLinks: [
        ResourceLink(title: 'Devfolio — Indian Hackathons', url: 'https://devfolio.co/hackathons', type: ResourceType.website),
        ResourceLink(title: 'MLH — Global Hackathons', url: 'https://mlh.io/', type: ResourceType.website),
      ],
    ),
  ];

  // ───────────────────────── MECHANICAL ENGINEERING ─────────────────────────

  final List<MilestoneModel> _mechanicalEngineerRoadmap = const [
    MilestoneModel(
      id: 'me-1',
      title: 'Physics & Calculus Foundation',
      description: 'Build strong foundations in mechanics, calculus, and applied physics.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '9-10',
      badgeId: 'badge_physics_pro',
      requiredSkills: ['Mechanics', 'Calculus', 'Vectors'],
      resourceLinks: [
        ResourceLink(title: 'Khan Academy — Physics', url: 'https://www.khanacademy.org/science/physics', type: ResourceType.website),
        ResourceLink(title: 'HC Verma — Concepts of Physics', url: 'https://www.amazon.in/Concepts-Physics-Vol-HC-Verma/dp/8177091875', type: ResourceType.book),
      ],
    ),
    MilestoneModel(
      id: 'me-2',
      title: 'Tinkering & Workshop',
      description: 'Join ATL lab, robotics club, or start building with Arduino/Raspberry Pi.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '9-10',
      badgeId: 'badge_tinkerer',
      requiredSkills: ['Arduino', 'Basic Electronics', 'CAD Basics'],
      resourceLinks: [
        ResourceLink(title: 'Arduino Official Tutorials', url: 'https://www.arduino.cc/en/Tutorial/HomePage', type: ResourceType.website),
        ResourceLink(title: 'Tinkercad — 3D Design', url: 'https://www.tinkercad.com/', type: ResourceType.course),
      ],
    ),
    MilestoneModel(
      id: 'me-3',
      title: 'Thermodynamics & Fluid Mechanics',
      description: 'Deep dive into energy systems, heat transfer, and fluid dynamics.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_thermo',
      requiredSkills: ['Entropy', 'Heat Transfer', 'Fluid Flow'],
      resourceLinks: [
        ResourceLink(title: 'NPTEL — Thermodynamics', url: 'https://nptel.ac.in/', type: ResourceType.course),
        ResourceLink(title: 'Prof. Walter Lewin — MIT OCW', url: 'https://www.youtube.com/watch?v=4a0FbQdH3dY', type: ResourceType.video),
      ],
    ),
    MilestoneModel(
      id: 'me-4',
      title: 'CAD & Manufacturing',
      description: 'Learn SolidWorks, AutoCAD, and 3D printing prototyping.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_cad_master',
      requiredSkills: ['AutoCAD', 'SolidWorks', '3D Printing'],
      resourceLinks: [
        ResourceLink(title: 'SolidWorks Tutorials', url: 'https://www.youtube.com/user/SolidWorks', type: ResourceType.video),
        ResourceLink(title: 'Fusion 360 — Free for Students', url: 'https://www.autodesk.com/products/fusion-360/students-teachers', type: ResourceType.course),
      ],
    ),
    MilestoneModel(
      id: 'me-5',
      title: 'JEE / MHT-CET Preparation',
      description: 'Systematic entrance exam preparation for engineering colleges.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_exam_ready',
      requiredSkills: ['Physics', 'Chemistry', 'Mathematics'],
      resourceLinks: [
        ResourceLink(title: 'Allen — JEE Prep', url: 'https://www.allen.ac.in/', type: ResourceType.website),
        ResourceLink(title: 'Vedantu — Free Classes', url: 'https://www.vedantu.com/', type: ResourceType.course),
      ],
    ),
  ];

  // ───────────────────────── CREATIVE / DESIGN ─────────────────────────

  final List<MilestoneModel> _creativeRoadmap = const [
    MilestoneModel(
      id: 'cr-1',
      title: 'Design Thinking & Principles',
      description: 'Learn color theory, typography, layout, and visual hierarchy.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '9-10',
      badgeId: 'badge_design_eye',
      requiredSkills: ['Color Theory', 'Typography', 'Composition'],
      resourceLinks: [
        ResourceLink(title: 'Canva Design School', url: 'https://www.canva.com/designschool/', type: ResourceType.course),
        ResourceLink(title: 'The Futur — YouTube', url: 'https://www.youtube.com/@thefutur', type: ResourceType.video),
        ResourceLink(title: 'Refactoring UI', url: 'https://www.refactoringui.com/', type: ResourceType.book),
      ],
    ),
    MilestoneModel(
      id: 'cr-2',
      title: 'Digital Tools Mastery',
      description: 'Get fluent with Figma, Photoshop, Illustrator, or Procreate.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '9-10',
      badgeId: 'badge_tool_master',
      requiredSkills: ['Figma', 'Photoshop', 'Illustrator'],
      resourceLinks: [
        ResourceLink(title: 'Figma — Official Tutorials', url: 'https://www.youtube.com/@Figma', type: ResourceType.video),
        ResourceLink(title: 'Photoshop in 13 Minutes', url: 'https://www.youtube.com/watch?v=IyR_uYsRdPs', type: ResourceType.video),
      ],
    ),
    MilestoneModel(
      id: 'cr-3',
      title: 'Build Your Portfolio',
      description: 'Create a stunning portfolio on Behance, Dribbble, or a personal site.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_portfolio',
      requiredSkills: ['Behance', 'Personal Branding', 'Case Studies'],
      resourceLinks: [
        ResourceLink(title: 'Behance — Showcase', url: 'https://www.behance.net/', type: ResourceType.website),
        ResourceLink(title: 'How to Build a Design Portfolio', url: 'https://www.youtube.com/watch?v=0JFYLma0Hpk', type: ResourceType.video),
      ],
    ),
    MilestoneModel(
      id: 'cr-4',
      title: 'Freelancing & NID/NIFT Prep',
      description: 'Start freelance gigs and prepare for design entrance exams.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_freelancer',
      requiredSkills: ['Client Work', 'NID Exam', 'NIFT Exam'],
      resourceLinks: [
        ResourceLink(title: 'Fiverr — Start Freelancing', url: 'https://www.fiverr.com/', type: ResourceType.website),
        ResourceLink(title: 'NID Entrance Guide', url: 'https://www.nid.edu/', type: ResourceType.website),
      ],
    ),
  ];

  // ───────────────────────── MEDICAL ─────────────────────────

  final List<MilestoneModel> _medicalRoadmap = const [
    MilestoneModel(
      id: 'md-1',
      title: 'Biology Foundation',
      description: 'Strengthen NCERT Biology, understand cell biology, and anatomy basics.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '9-10',
      badgeId: 'badge_bio_basics',
      requiredSkills: ['Biology', 'Human Anatomy', 'Cell Biology'],
      resourceLinks: [
        ResourceLink(title: 'Khan Academy — Biology', url: 'https://www.khanacademy.org/science/biology', type: ResourceType.website),
        ResourceLink(title: 'Amoeba Sisters — YouTube', url: 'https://www.youtube.com/@AmoebaSisters', type: ResourceType.video),
        ResourceLink(title: 'NCERT Biology Textbooks', url: 'https://ncert.nic.in/textbook.php', type: ResourceType.book),
      ],
    ),
    MilestoneModel(
      id: 'md-2',
      title: 'Chemistry & Organic Chem',
      description: 'Master organic chemistry, chemical reactions, and biochemistry.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '9-10',
      badgeId: 'badge_chem_whiz',
      requiredSkills: ['Organic Chemistry', 'Biochemistry', 'Lab Skills'],
      resourceLinks: [
        ResourceLink(title: 'Organic Chemistry Tutor', url: 'https://www.youtube.com/@TheOrganicChemistryTutor', type: ResourceType.video),
        ResourceLink(title: 'Brilliant — Chemistry', url: 'https://brilliant.org/', type: ResourceType.course),
      ],
    ),
    MilestoneModel(
      id: 'md-3',
      title: 'NEET Preparation',
      description: 'Structured NEET preparation with mock tests, revision, and mentoring.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_neet_warrior',
      requiredSkills: ['NEET Syllabus', 'Mock Tests', 'Time Management'],
      resourceLinks: [
        ResourceLink(title: 'Physics Wallah — NEET', url: 'https://www.youtube.com/@PhysicsWallah', type: ResourceType.video),
        ResourceLink(title: 'Allen NEET Prep', url: 'https://www.allen.ac.in/neet/', type: ResourceType.course),
        ResourceLink(title: 'MTG NEET Books', url: 'https://mtg.in/', type: ResourceType.book),
      ],
    ),
    MilestoneModel(
      id: 'md-4',
      title: 'Clinical Exposure & Volunteering',
      description: 'Volunteer at hospitals, attend medical workshops, shadow doctors.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_healer',
      requiredSkills: ['Clinical Observation', 'Empathy', 'First Aid'],
      resourceLinks: [
        ResourceLink(title: 'Red Cross — First Aid Course', url: 'https://www.redcross.org/', type: ResourceType.website),
        ResourceLink(title: 'Medscape — Medical Articles', url: 'https://www.medscape.com/', type: ResourceType.website),
      ],
    ),
    MilestoneModel(
      id: 'md-5',
      title: 'Med School Applications',
      description: 'Prepare applications, SOPs, and counselling for MBBS admissions.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_accepted',
      requiredSkills: ['SOP Writing', 'Counselling', 'Interview Skills'],
      resourceLinks: [
        ResourceLink(title: 'SOP Writing Tips', url: 'https://www.shemmassianconsulting.com/', type: ResourceType.website),
      ],
    ),
  ];

  // ───────────────────────── GENERAL / FALLBACK ─────────────────────────

  final List<MilestoneModel> _generalRoadmap = const [
    MilestoneModel(
      id: 'gen-1',
      title: 'Self-Discovery & Aptitude',
      description: 'Take aptitude tests, explore interests, and identify your strengths.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '9-10',
      badgeId: 'badge_self_aware',
      requiredSkills: ['Self Reflection', 'Aptitude Testing', 'Journaling'],
      resourceLinks: [
        ResourceLink(title: '16Personalities — Free Test', url: 'https://www.16personalities.com/', type: ResourceType.website),
        ResourceLink(title: 'Ikigai — Book', url: 'https://www.amazon.in/Ikigai-Japanese-Secret-Long-Happy/dp/0143130722', type: ResourceType.book),
      ],
    ),
    MilestoneModel(
      id: 'gen-2',
      title: 'Career Exploration',
      description: 'Research 5+ career paths. Talk to professionals. Attend webinars.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '9-10',
      badgeId: 'badge_explorer',
      requiredSkills: ['Research', 'Networking', 'Critical Thinking'],
      resourceLinks: [
        ResourceLink(title: 'LinkedIn Career Explorer', url: 'https://www.linkedin.com/career-explorer/', type: ResourceType.website),
        ResourceLink(title: 'Coursera — Explore Careers', url: 'https://www.coursera.org/', type: ResourceType.course),
      ],
    ),
    MilestoneModel(
      id: 'gen-3',
      title: 'Skill Building Sprint',
      description: 'Pick one skill area and do a 30-day challenge to build competence.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_skill_up',
      requiredSkills: ['Discipline', 'Goal Setting', 'Execution'],
      resourceLinks: [
        ResourceLink(title: 'Atomic Habits — James Clear', url: 'https://jamesclear.com/atomic-habits', type: ResourceType.book),
        ResourceLink(title: 'Skillshare — Learn Anything', url: 'https://www.skillshare.com/', type: ResourceType.course),
      ],
    ),
    MilestoneModel(
      id: 'gen-4',
      title: 'Entrance Exam Strategy',
      description: 'Create a study schedule, join coaching, and practice with mocks.',
      status: 'locked',
      progress: 0.0,
      gradeTarget: '11-12',
      badgeId: 'badge_strategic',
      requiredSkills: ['Planning', 'Mock Tests', 'Time Management'],
      resourceLinks: [
        ResourceLink(title: 'Exam Strategies — Thomas Frank', url: 'https://www.youtube.com/@ThomasFrank', type: ResourceType.video),
      ],
    ),
  ];
}
