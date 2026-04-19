class DocumentTemplate {
  final String id;
  final String category; // 'resumes', 'sops'
  final String title;
  final String summary;
  final String content;

  const DocumentTemplate({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.content,
  });
}

class DocumentTemplatesDb {
  static const List<DocumentTemplate> resumes = [
    DocumentTemplate(
      id: 'r1',
      category: 'resumes',
      title: 'Junior Software Engineer',
      summary: 'Focuses on projects, languages, and technical problem-solving.',
      content: '''
[Your Name]
[Phone] | [Email] | [LinkedIn] | [GitHub]

EDUCATION
B.S. in Computer Science - [University Name]
Graduation: May 2024 | GPA: 3.8/4.0

TECHNICAL SKILLS
Languages: Python, JavaScript/TypeScript, Java, C++
Frameworks: React, Flutter, Node.js, Express
Tools: Git, Docker, AWS, PostgreSQL

PROJECTS
E-Commerce Web App (React, Node.js, Stripe)
- Designed and developed a full-stack e-commerce platform processing over 500+ mock transactions.
- Decreased API response time by 20% using Redis caching.

AI Chatbot (Python, OpenAI API)
- Integrated GPT-4 into a custom customer service bot, resolving common queries with 85% accuracy.

EXPERIENCE
Software Engineering Intern | [Company Name]
Summer 2023
- Built internal dashboard using React and Redux, improving data tracking efficiency by 15%.
- Collaborated with QA team to write unit tests achieving 90% code coverage.
''',
    ),
    DocumentTemplate(
      id: 'r2',
      category: 'resumes',
      title: 'Business & Marketing',
      summary: 'Focuses on metrics, campaigns, and communication skills.',
      content: '''
[Your Name]
[Phone] | [Email] | [LinkedIn]

EDUCATION
B.A. in Business Administration - [University Name]
Graduation: May 2024

SKILLS
Digital Marketing, SEO/SEM, Content Strategy, Market Research, Google Analytics, Canva

EXPERIENCE
Marketing Intern | [Company Name]
Jan 2023 - Present
- Managed social media accounts, increasing Instagram engagement by 40% in 6 months.
- Coordinated email marketing campaigns with an open rate of 25% across 5,000+ subscribers.

Campus Ambassador | [Brand Name]
Aug 2022 - Dec 2022
- Organized 3 campus events driving 200+ app downloads.
- Conducted surveys to gather student feedback on product features.
''',
    ),
    DocumentTemplate(
      id: 'r3',
      category: 'resumes',
      title: 'Creative Designer',
      summary: 'Focuses on portfolio, visual tools, and branding experience.',
      content: '''
[Your Name]
[Phone] | [Email] | [Portfolio Link] | [Behance/Dribbble]

EDUCATION
B.F.A. in Graphic Design - [University Name]
Graduation: May 2024

SKILLS
UI/UX Design, Branding, Typography, Illustration, Adobe Creative Suite (Photoshop, Illustrator, InDesign, Figma)

EXPERIENCE
Design Intern | [Agency Name]
June 2023 - Present
- Created social media assets for 10+ clients, maintaining brand consistency across all platforms.
- Redesigned company newsletters, increasing click-through rates by 22% in the first quarter.

Freelance Designer
2022 - 2023
- Developed visual identity for 3 local startups, including logos, business cards, and style guides.
- Collaborated with developers to ensure high-fidelity UI designs were implemented accurately.
''',
    ),
  ];

  static const List<DocumentTemplate> sops = [
    DocumentTemplate(
      id: 's1',
      category: 'sops',
      title: 'MS in Computer Science',
      summary: 'Technical SOP focusing on research interests and academic preparation.',
      content: '''
As the world shifts toward data-driven decision-making, my fascination with Artificial Intelligence and Machine Learning has grown from a casual interest into a professional pursuit. I am writing to apply for the MS in Computer Science program at [University Name], where I intend to deepen my research in natural language processing and computer vision.

During my undergraduate studies at [Undergrad University], I maintained a 3.8 GPA and led a senior project focused on building an AI-powered diagnostic tool for medical imaging. This project not only honed my skills in Python and TensorFlow but also taught me the profound impact technology can have on healthcare.

[University Name] stands out to me because of the groundbreaking work at the [Specific Lab Name]. I am particularly inspired by Dr. [Professor Name]'s research on AI ethics and model interpretability. I hope to contribute my expertise in neural networks while learning from the diverse academic community at your institution.

Ultimately, this program will equip me with the advanced knowledge required to innovate within the tech industry and bridge the gap between academic research and real-world application.
''',
    ),
    DocumentTemplate(
      id: 's2',
      category: 'sops',
      title: 'MBA Program',
      summary: 'Business SOP focusing on leadership, career trajectory, and networking.',
      content: '''
The fast-paced evolution of global markets requires leaders who can blend strategic foresight with technological agility. After spending three years in management consulting at [Company Name], I am excited to apply for the MBA program at [University Name] to transition into a leadership role within product management.

Throughout my career, I have successfully managed cross-functional teams and driven cost-saving initiatives resulting in a 15% reduction in operational expenses for key clients. While these experiences have built my foundational business acumen, I recognize the need to develop advanced skills in marketing strategy and corporate finance to achieve my long-term goals.

I am particularly drawn to [University Name] due to its strong focus on experiential learning and the robust alumni network in the tech sector. The opportunity to participate in the [Specific Program/Club] perfectly aligns with my ambition to lead product teams in launching innovative software solutions.

I am confident that my background in consulting, combined with my drive to innovate, will allow me to be a valuable contributor to the dynamic environment at [University Name].
''',
    ),
    DocumentTemplate(
      id: 's3',
      category: 'sops',
      title: 'Ph.D. Statement of Purpose',
      summary: 'Academic research-heavy statement focusing on original contribution.',
      content: '''
My academic journey has been driven by a singular question: how can we build more resilient urban infrastructures in the face of rapid climate change? I am writing to apply for the Doctoral program in Civil Engineering at [University Name] to investigate adaptive structural designs for earthquake-prone coastal regions.

Having completed my Master's at [University Name] with a thesis on seismic isolation systems, I have published two peer-reviewed articles in the [Journal Name]. These investigations revealed a critical gap in current modeling techniques for high-rise timber structures—a gap I intend to bridge during my Ph.D. research under the mentorship of Professor [Professor Name].

I have chosen [University Name] because of its state-of-the-art earthquake simulation facilities and its interdisciplinary approach to urban resilience. I am excited to collaborate with the [Lab Name] and contribute to the ongoing [Specific Project] which perfectly complements my research background.

My long-term goal is to transition into an academic career where I can lead a research group dedicated to sustainable and safe global infrastructure.
''',
    ),
  ];

  static List<DocumentTemplate> getByCategory(String category) {
    if (category == 'resumes') return resumes;
    if (category == 'sops') return sops;
    return [];
  }
}
