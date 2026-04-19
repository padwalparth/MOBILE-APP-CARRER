import '../../domain/entities/chat_message.dart';

class CareerData {
  static List<CareerTrack> getInitialRecommendations(String favSubject, String curiosity) {
    final sub = favSubject.toLowerCase();
    
    if (sub.contains('math') || sub.contains('physics') || sub.contains('comput')) {
      return techTracks;
    }
    if (sub.contains('bio') || sub.contains('chemistry') || sub.contains('medical')) {
      return medicalTracks;
    }
    if (sub.contains('econ') || sub.contains('commerce') || sub.contains('account')) {
      return commerceTracks;
    }
    if (sub.contains('hist') || sub.contains('geog') || sub.contains('art') || sub.contains('music')) {
      return artsTracks;
    }
    return techTracks; // Default fallback
  }

  static List<CareerTrack> get techTracks => [softwareEngineering, aiMlEngineer, techEntrepreneur];
  static List<CareerTrack> get medicalTracks => [doctorMbbs, biotechResearcher];
  static List<CareerTrack> get commerceTracks => [charteredAccountant, productManager, financeAnalyst];
  static List<CareerTrack> get artsTracks => [civilServices, journalismMedia, uxDesign];

  static final softwareEngineering = CareerTrack(
    id: 'software_engineering',
    name: 'Software Engineering',
    emoji: '💻',
    trackType: 'common',
    description: 'Build the apps and systems that power the world. High demand, great pay, remote-friendly.',
    salaryRange: '₹6–35 LPA',
    topInstitutions: [
      const GovernmentInstitution(name: 'IIT Bombay', city: 'Mumbai', admissionCriteria: 'JEE Advanced'),
      const GovernmentInstitution(name: 'NIT Trichy', city: 'Tiruchirappalli', admissionCriteria: 'JEE Main'),
    ],
    freeCourses: [
      const FreeCourse(name: 'CS50 Intro', platform: 'Harvard', url: 'https://cs50.harvard.edu'),
    ],
    alumniStory: 'Priya, 28, SDE-2 at Zomato. "I work on systems used by 5 crore people daily."',
    alternateYouDay: '7:30am: Wake up. Check GitHub. 9am: Standup. Build features for 2 million users.',
    faqs: const [
      CareerFAQ(question: 'Is AI going to replace Software Engineers?', answer: 'No, but it will change how we work. AI handles the boilerplate, so engineers focus on complex problem solving and architecture.'),
      CareerFAQ(question: 'Do I need to be a Math genius?', answer: 'Not for most roles. Logical thinking is more important than advanced calculus. However, competitive programming does require good logic.'),
      CareerFAQ(question: 'Can I get a job without a degree?', answer: 'Yes, but it is harder in India. A Tier-1 degree gets you the interview; your skills get you the job.'),
      CareerFAQ(question: 'Which language should I start with?', answer: 'Python for beginners or Java/C++ if you want to understand computer fundamentals deeply.'),
      CareerFAQ(question: 'What is the work-life balance like?', answer: 'In product companies like Google or Zoho, it is usually good. In early-stage startups, it can be intense.'),
      CareerFAQ(question: 'How do I land my first internship?', answer: 'Build personal projects, host them on GitHub, and optimize your LinkedIn profile. Use platforms like Internshala.'),
      CareerFAQ(question: 'What is a "Full Stack" developer?', answer: 'Someone who can work on both the "Front-end" (what users see) and "Back-end" (database and logic) of an app.'),
      CareerFAQ(question: 'Are high CP (Competitive Programming) ranks necessary?', answer: 'For top HFTs and some product companies, yes. For most service and product firms, solid DSA and projects are enough.'),
      CareerFAQ(question: 'Is remote work permanent in tech?', answer: 'Many Indian startups now offer remote or hybrid roles, which is great for savings and work-life balance.'),
      CareerFAQ(question: 'What is the salary after 5 years?', answer: 'A skilled SDE-2 in a good product company can easily earn ₹25–45 LPA in India.'),
    ],
  );

  static final aiMlEngineer = CareerTrack(
    id: 'ai_ml_engineer',
    name: 'AI/ML Engineer',
    emoji: '🤖',
    trackType: 'emerging',
    description: 'The hottest field of the decade. Build intelligent systems and generative AI.',
    salaryRange: '₹8–50 LPA',
    topInstitutions: [
      const GovernmentInstitution(name: 'IISc Bangalore', city: 'Bangalore', admissionCriteria: 'JEE/GATE'),
      const GovernmentInstitution(name: 'IIT Madras', city: 'Chennai', admissionCriteria: 'JEE Advanced'),
    ],
    freeCourses: [
      const FreeCourse(name: 'ML by Andrew Ng', platform: 'Coursera', url: 'https://coursera.org'),
    ],
    alumniStory: 'Arjun, 27. "I build AI that predicts crop disease for farmers. Very satisfying."',
    alternateYouDay: '9am: Review model metrics. 11am: Experiment with a new architecture.',
    faqs: const [
      CareerFAQ(question: 'What is the difference between Data Science and ML Engineering?', answer: 'Data Science focuses on insights and statistics; ML Engineering focuses on building and deploying production-ready models.'),
      CareerFAQ(question: 'Is Python the only language used?', answer: 'Mostly yes, but C++ is used for high-performance ML systems and R is used for research.'),
      CareerFAQ(question: 'How much Math is actually needed?', answer: 'Linear Algebra, Statistics, and Calculus are the bedrock of ML. You need to understand how models work mathematically.'),
      CareerFAQ(question: 'Can a Class 12 student start learning AI?', answer: 'Absolutely! Start with basic Python and then learn NumPy and Pandas. Do not rush into Deep Learning.'),
      CareerFAQ(question: 'What are the top AI companies in India?', answer: 'Google Research India, Adobe, Fractal Analytics, and many high-growth startups like Sarvam AI.'),
      CareerFAQ(question: 'Is a Master’s degree necessary?', answer: 'Not mandatory, but many research-heavy roles prefer a Master’s or PhD in AI/Data Science.'),
      CareerFAQ(question: 'What is "Generative AI"?', answer: 'AI that creates new content (text, images, code) like ChatGPT or Midjourney. This is a booming specialization.'),
      CareerFAQ(question: 'Which hardware do I need to learn?', answer: 'A laptop with a GPU helps, but you can use free tools like Google Colab or Kaggle for cloud-based computing.'),
      CareerFAQ(question: 'What are "Kaggle Competitions"?', answer: 'Global data science contests where you solve real-world problems. Great for building your resume.'),
      CareerFAQ(question: 'What is the shelf-life of AI skills?', answer: 'Fast-moving. You must be a "forever student" to stay relevant in this field.'),
    ],
  );

  static final techEntrepreneur = CareerTrack(
    id: 'tech_entrepreneur',
    name: 'Tech Entrepreneur',
    emoji: '🚀',
    trackType: 'hybrid',
    description: 'Combine your technical + curiosity skills to build your own product/startup.',
    salaryRange: '₹0 – Unlimited',
    topInstitutions: [
      const GovernmentInstitution(name: 'IIT Bombay (E-Cell)', city: 'Mumbai', admissionCriteria: 'JEE Advanced'),
      const GovernmentInstitution(name: 'BITS Pilani', city: 'Pilani', admissionCriteria: 'BITSAT'),
    ],
    freeCourses: [
      const FreeCourse(name: 'Startup Class', platform: 'Y Combinator', url: 'https://startupclass.samaltman.com/'),
    ],
    alumniStory: 'Sneha, 27. "Launched my app in 3rd year. Raised ₹1.2 Cr seed. Most alive I\'ve ever felt."',
    alternateYouDay: '7am: Check app metrics. 11am: Investor call. 2pm: User feedback session.',
    faqs: const [
      CareerFAQ(question: 'Should I start a startup right after college?', answer: 'It depends. Working at a fast-growing startup for 2 years first can teach you more about operations and mistakes than doing it alone.'),
      CareerFAQ(question: 'Do I need an MBA to be a founder?', answer: 'No. Most successful tech founders are engineers who understand the product deeply. MBA helps with networking later.'),
      CareerFAQ(question: 'How do I find a co-founder?', answer: 'Look for someone with complementary skills (e.g., if you are technical, find a marketing/sales person) and shared values.'),
      CareerFAQ(question: 'What is "Seed Funding"?', answer: 'The initial money used to prove your idea. It usually comes from Angel investors or VCs.'),
      CareerFAQ(question: 'What is a "Pivot"?', answer: 'When a startup realizes their original idea isn\'t working and changes direction based on market feedback.'),
      CareerFAQ(question: 'Is failing a startup bad for my career?', answer: 'In tech, failing a startup is seen as a badge of honor. You will be highly hirable as a "Lead" or "PM" later.'),
      CareerFAQ(question: 'How do I protect my idea?', answer: 'Ideas are worth 1%, execution is 99%. Don\'t worry about NDAs; focus on building a product people want.'),
      CareerFAQ(question: 'What is "Equity"?', answer: 'Ownership of the company. Founders give equity to investors and early employees to align incentives.'),
      CareerFAQ(question: 'What is a "Unicorn"?', answer: 'A startup valued at over \$1 Billion (₹8300+ Crores). India has 100+ unicorns.'),
      CareerFAQ(question: 'What is the biggest cause of startup failure?', answer: 'Building something that nobody actually needs. Always validate with users before building.'),
    ],
  );

  static final doctorMbbs = CareerTrack(
    id: 'doctor_mbbs',
    name: 'Doctor (MBBS + MD)',
    emoji: '🩺',
    trackType: 'common',
    description: 'The most respected profession in India. Long path, but deeply fulfilling. Requires NEET-UG.',
    salaryRange: '₹6–80 LPA',
    topInstitutions: [
      const GovernmentInstitution(name: 'AIIMS New Delhi', city: 'New Delhi', admissionCriteria: 'NEET-UG Top 50'),
      const GovernmentInstitution(name: 'MAMC Delhi', city: 'New Delhi', admissionCriteria: 'NEET-UG'),
    ],
    freeCourses: [
      const FreeCourse(name: 'NEET Bio Masterclass', platform: 'YouTube', url: 'https://youtube.com'),
    ],
    alumniStory: 'Dr. Rahul, 28. "The day a 3-year-old patient recovered under my care, it was all worth it."',
    alternateYouDay: '6am: Ward rounds. 8am: OPD — 30 patients. 5pm: Research on a complex case.',
    faqs: const [
      CareerFAQ(question: 'How many years does it take to become a specialist?', answer: 'MBBS (5.5y) + MD/MS (3y) + optional DM/MCh (3y). Total 8.5 to 11.5 years.'),
      CareerFAQ(question: 'Is NEET PG harder than NEET UG?', answer: 'Yes, because the competition is among qualified doctors for very few specialized seats.'),
      CareerFAQ(question: 'Can I practice abroad after MBBS from India?', answer: 'Yes, but you must clear licensing exams like USMLE (USA), PLAB (UK), or AMC (Australia).'),
      CareerFAQ(question: 'What is the role of technology in surgery?', answer: 'Robotic surgery (Da Vinci system) and AI-assisted diagnostics are becoming massive in Indian top-tier hospitals.'),
      CareerFAQ(question: 'Is it possible to have a social life as a med student?', answer: 'It is challenging but possible. Time management is the most important skill you will learn besides medicine.'),
      CareerFAQ(question: 'What is "Rural Service Bond"?', answer: 'Many states require govt college students to work in rural areas for 1-2 years after graduation or pay a fine.'),
      CareerFAQ(question: 'Which specialization has the best work-life balance?', answer: 'Usually Dermatology, Radiology, or Ophthalmology compared to high-stress fields like Cardiac Surgery.'),
      CareerFAQ(question: 'How much do Resident Doctors earn?', answer: 'In govt hospitals, it ranges from ₹60,000 to ₹1,10,000 per month depending on the city.'),
      CareerFAQ(question: 'Is private practice better than a hospital job?', answer: 'Private practice offers more freedom and higher income long-term but requires huge initial investment.'),
      CareerFAQ(question: 'Is medicine becoming too crowded?', answer: 'Specialists are still in massive shortage in India, especially in Tier-2 and Tier-3 cities.'),
    ],
  );

  static final biotechResearcher = CareerTrack(
    id: 'biotech_researcher',
    name: 'Biotech / Research Scientist',
    emoji: '🧬',
    trackType: 'emerging',
    description: 'Work on medicines, GMO crops, or cancer research. India needs more scientists!',
    salaryRange: '₹5–40 LPA',
    topInstitutions: [
      const GovernmentInstitution(name: 'IISc Bangalore', city: 'Bangalore', admissionCriteria: 'IAT / JEE'),
      const GovernmentInstitution(name: 'IISER Pune', city: 'Pune', admissionCriteria: 'IAT'),
    ],
    freeCourses: [
      const FreeCourse(name: 'Bioinformatics', platform: 'Coursera', url: 'https://coursera.org'),
    ],
    alumniStory: 'Divya, 27. "I study how gut bacteria affect brain health at TIFR. Fascinating puzzle."',
    alternateYouDay: '8am: Lab meeting. 10am: PCR assays. 3pm: Reading a new Nature paper.',
    faqs: const [
      CareerFAQ(question: 'What is the starting salary in research?', answer: 'As a Junior Research Fellow (JRF), you earn ~₹37,000 + HRA. In the pharma industry, it starts at ₹5–8 LPA.'),
      CareerFAQ(question: 'Is a PhD necessary for a good career?', answer: 'For high-level scientist roles and academia, yes. For quality control or sales in biotech firms, a Master\'s is enough.'),
      CareerFAQ(question: 'What is "Bio-informatics"?', answer: 'A blend of Biology and Computer Science used to analyze DNA and protein data. Very high paying right now.'),
      CareerFAQ(question: 'Can I work in Biotech after Class 12 Commerce?', answer: 'No. You need a background in Biology and Chemistry for undergraduate biotech courses.'),
      CareerFAQ(question: 'What are the top biotech hubs in India?', answer: 'Bangalore (Biocon), Hyderabad (Bharat Biotech), and Pune (Serum Institute).'),
      CareerFAQ(question: 'What is "Gene Editing" (CRISPR)?', answer: 'A revolutionary tech to edit DNA. It is the future of curing genetic diseases and a massive research area.'),
      CareerFAQ(question: 'Is there a risk of working with pathogens?', answer: 'Labs have strict Biosafety Levels (BSL 1–4). Researchers are trained with high-level safety protocols.'),
      CareerFAQ(question: 'How do I get a research internship?', answer: 'Look for programs like the Summer Research Fellowship (IAS-INSA) or email professors directly with a CV.'),
      CareerFAQ(question: 'Can I transition from Biotech to Data Science?', answer: 'Yes, many biotech researchers with coding skills become powerful Data Scientists in healthcare.'),
      CareerFAQ(question: 'What is the impact of Biotech on climate change?', answer: 'Big. We are building lab-grown meat, biofuels, and plastic-eating bacteria to save the planet.'),
    ],
  );

  static final uxDesign = CareerTrack(
    id: 'ux_design',
    name: 'UX/UI Design',
    emoji: '🎨',
    trackType: 'hybrid',
    description: 'Combine creative arts with human psychology to design products people love.',
    salaryRange: '₹5–25 LPA',
    topInstitutions: [
      const GovernmentInstitution(name: 'NID Ahmedabad', city: 'Ahmedabad', admissionCriteria: 'NID DAT'),
      const GovernmentInstitution(name: 'IIT Bombay (IDC)', city: 'Mumbai', admissionCriteria: 'UCEED/CEED'),
    ],
    freeCourses: [
      const FreeCourse(name: 'Google UX Design', platform: 'Coursera', url: 'https://coursera.org'),
    ],
    alumniStory: 'Nandini, 27. "Design the travel experience for 5 million users at MakeMyTrip. Art is useful!"',
    alternateYouDay: '9am: Review user data. 11am: High-fidelity design in Figma. 2pm: Usability testing.',
    faqs: const [
      CareerFAQ(question: 'Do I need to know how to draw?', answer: 'Not really. UX is about problem solving and digital layout. Basic sketching for wireframes is enough.'),
      CareerFAQ(question: 'What is the difference between UI and UX?', answer: 'UX (User Experience) is about how it works; UI (User Interface) is about how it looks.'),
      CareerFAQ(question: 'Do UX designers need to code?', answer: 'No, but understanding basic HTML/CSS helps you communicate better with engineers.'),
      CareerFAQ(question: 'Which tool should I learn first?', answer: 'Figma is the industry standard. It is free for individuals and easy to start.'),
      CareerFAQ(question: 'Is UX a good career for introverts?', answer: 'Yes, for the design part. But you must be able to present your ideas and interview users effectively.'),
      CareerFAQ(question: 'How do I build a portfolio?', answer: 'Pick 3 real-world problems, design solutions for them, and document your "process" (why you made those choices).'),
      CareerFAQ(question: 'Can I switch from Engineering to Design?', answer: 'Yes! "Product Designers" with engineering backgrounds are highly valued because they understand feasibility.'),
      CareerFAQ(question: 'What is "User Research"?', answer: 'The process of talking to real people to find their pain points before you even start designing.'),
      CareerFAQ(question: 'Is UX design becoming saturated?', answer: 'Junior roles are competitive, but there is a massive shortage of "Senior UX Designers" who understand business strategy.'),
      CareerFAQ(question: 'Can I work as a freelancer?', answer: 'Absolutely. Many designers earn more as freelancers for global clients than in full-time Indian jobs.'),
    ],
  );

  static final productManager = CareerTrack(
    id: 'product_manager',
    name: 'Product Manager',
    emoji: '🎯',
    trackType: 'emerging',
    description: 'Sit at the intersection of business, tech, and users. Build products millions love.',
    salaryRange: '₹10–40 LPA',
    topInstitutions: [
      const GovernmentInstitution(name: 'IIM Ahmedabad', city: 'Ahmedabad', admissionCriteria: 'CAT'),
      const GovernmentInstitution(name: 'ISB Hyderabad', city: 'Hyderabad', admissionCriteria: 'GMAT/GRE'),
    ],
    freeCourses: [
      const FreeCourse(name: 'PM Principles', platform: 'Reforge', url: 'https://reforge.com'),
    ],
    alumniStory: 'Vikram, 28. "Own the Scheduled Delivery feature at Swiggy. Best accident of my life!"',
    alternateYouDay: '8am: Review user metrics. 10am: Research interviews. 3pm: Write Product Requirement Docs.',
    faqs: const [
      CareerFAQ(question: 'Is PM a "Manager" role for freshers?', answer: 'In tech, yes. You don\'t manage "people" initially, you manage the "product" roadmap and priorities.'),
      CareerFAQ(question: 'What skills does a PM need?', answer: 'Prioritization, empathy for users, basic data analysis, and excellent communication.'),
      CareerFAQ(question: 'Do I need a technical background?', answer: 'It helps massively in Indian tech startups, but "Product Sense" and curiosity are more important.'),
      CareerFAQ(question: 'What is a "PRD"?', answer: 'Product Requirements Document — a detailed guide for engineers on what to build and why.'),
      CareerFAQ(question: 'How is a PM different from a Project Manager?', answer: 'A Project Manager focus on "How" and "When"; a Product Manager focuses on "What" and "Why".'),
      CareerFAQ(question: 'What is "Minimum Viable Product" (MVP)?', answer: 'The simplest version of a product that can be launched to test a business idea.'),
      CareerFAQ(question: 'How do PMs handle disagreements with engineers?', answer: 'By using data and user feedback rather than "expert opinion" to make decisions.'),
      CareerFAQ(question: 'What is the growth path of a PM?', answer: 'APM → PM → Senior PM → Group PM → VP Product → CPO (Chief Product Officer).'),
      CareerFAQ(question: 'Are there certifications for PM?', answer: 'Certifications like PMP are for Project Management. For PM, real-world case studies and bootcamps are better.'),
      CareerFAQ(question: 'Is MBA mandatory for PM roles?', answer: 'No, but 70% of PM roles in top Indian firms (Flipkart, Razorpay) are filled by MBAs or experienced engineers.'),
    ],
  );

  static final civilServices = CareerTrack(
    id: 'civil_services',
    name: 'Civil Services (IAS/IPS)',
    emoji: '🏛',
    trackType: 'common',
    description: 'Lead India\'s administration. Immense power and the chance to change millions of lives.',
    salaryRange: '₹56k–2.5L / month',
    topInstitutions: [
      const GovernmentInstitution(name: 'UPSC Commission', city: 'New Delhi', admissionCriteria: 'UPSC CSE Exam'),
      const GovernmentInstitution(name: 'LBSNAA (Training)', city: 'Mussoorie', admissionCriteria: 'Final Selection'),
    ],
    freeCourses: [
      const FreeCourse(name: 'UPSC Prep', platform: 'YouTube', url: 'https://youtube.com'),
    ],
    alumniStory: 'Aditya, 28. "AIR 89. Now I am learning to govern a district. Nothing compares to this."',
    alternateYouDay: '6am: PT at LBSNAA. 9am: Governance lectures. 4pm: Field visits to nearby villages.',
    faqs: const [
      CareerFAQ(question: 'What is the success rate of UPSC?', answer: 'Roughly 0.01%. About 10 lakh apply for ~1000 seats.'),
      CareerFAQ(question: 'How many hours a day should I study?', answer: 'It’s about quality, not quantity. Most toppers study 8-10 hours of focused study during peak prep.'),
      CareerFAQ(question: 'Is coaching mandatory?', answer: 'No. With YouTube and online materials (Drishti, Vision IAS), self-study is perfectly viable now.'),
      CareerFAQ(question: 'What if I fail all my attempts?', answer: 'UPSC prep makes you incredibly knowledgeable. Many become great teachers, policy analysts, or join state PSCs.'),
      CareerFAQ(question: 'Can I choice my home state (Cadre)?', answer: 'It depends on your rank and vacancy. Top rankers have a better chance of getting their "Home Cadre".'),
      CareerFAQ(question: 'What is the role of an IAS officer in a district?', answer: 'They are the DM (District Magistrate) responsible for law, order, and all development work in that region.'),
      CareerFAQ(question: 'Do I get a car and house?', answer: 'Yes, government provides an official residence, car, and security based on your post and seniority.'),
      CareerFAQ(question: 'When should I start preparing?', answer: 'Ideally in the last year of graduation. Starting too early (Class 10) can lead to burnout.'),
      CareerFAQ(question: 'Which optional subject is best?', answer: 'One that you genuinely enjoy and have good study material for. Do not follow "trends".'),
      CareerFAQ(question: 'What is the most important part of the interview?', answer: 'Honesty and balanced thinking. They test your personality, not just your knowledge.'),
    ],
  );

  static final dataScientist = CareerTrack(
    id: 'data_scientist',
    name: 'Data Scientist',
    emoji: '📊🔍',
    trackType: 'common',
    description: 'Turn raw data into business gold. One of the most analytical and high-impact roles in tech.',
    salaryRange: '₹8–45 LPA',
    topInstitutions: [
      const GovernmentInstitution(name: 'ISI Kolkata', city: 'Kolkata', admissionCriteria: 'ISI Entrance'),
      const GovernmentInstitution(name: 'IIT Kharagpur', city: 'Kharagpur', admissionCriteria: 'JEE Advanced'),
    ],
    freeCourses: [
      const FreeCourse(name: 'Data Science Specialization', platform: 'Coursera', url: 'https://coursera.org'),
    ],
    alumniStory: 'Rohan, 29. "Analyzing user behavior at Netflix India to improve recommendations. Pure math fun."',
    alternateYouDay: '10am: Querying SQL databases. 1pm: Building predictive models. 4pm: Visualizing results for stakeholders.',
    faqs: const [
      CareerFAQ(question: 'Is Data Science dying because of AI?', answer: 'No, it is evolving. We now use AI to clean data, but interpreting results and business strategy still needs humans.'),
      CareerFAQ(question: 'What is the most important skill?', answer: 'Statistics and SQL. Coding is a tool, but "thinking in data" is the real skill.'),
      CareerFAQ(question: 'Should I learn R or Python?', answer: 'Python is more versatile for industry; R is great for academic research. Start with Python.'),
      CareerFAQ(question: 'What is "Big Data"?', answer: 'Datasets so large that traditional software can\'t handle them. Tools like Spark and Hadoop are used here.'),
      CareerFAQ(question: 'Where do Data Scientists work?', answer: 'Everywhere. E-commerce (Amazon), Finance (Banks), Healthcare, and even Sports.') ,
      CareerFAQ(question: 'Can I become a Data Scientist from a non-tech background?', answer: 'Yes, if you learn Statistics and Python well. Many Finance/Econ students excel here.'),
      CareerFAQ(question: 'What is "Data Cleaning"?', answer: 'The boring but essential part (80% of the job) where you fix missing or wrong data before analysis.'),
      CareerFAQ(question: 'What is a "Data Portfolio"?', answer: 'A collection of projects (on GitHub or Kaggle) that show you can solve real-world problems with data.'),
      CareerFAQ(question: 'Is a Master\'s in Statistics helpful?', answer: 'Massively. ISI and IIT stats graduates are among the highest-paid in this field.'),
      CareerFAQ(question: 'What is the career growth?', answer: 'Junior Analyst → Data Scientist → Senior DS → Principal DS → Head of Data Science.'),
    ],
  );
  
  static final journalismMedia = CareerTrack(
    id: 'journalism_media',
    name: 'Journalism & Media',
    emoji: '📰',
    trackType: 'emerging',
    description: 'Tell India''s stories. Digital media, investigative journalism, or filmmaking.',
    salaryRange: '₹3–50 LPA',
    topInstitutions: [
      const GovernmentInstitution(name: 'IIMC Delhi', city: 'New Delhi', admissionCriteria: 'IIMC Entrance'),
      const GovernmentInstitution(name: 'AJK MCRC Jamia', city: 'New Delhi', admissionCriteria: 'Jamia Entrance'),
    ],
    freeCourses: [
      const FreeCourse(name: 'Digital Storytelling', platform: 'Google News', url: 'https://newsinitiative.withgoogle.com'),
    ],
    alumniStory: 'Shreya, 27. "My story led to an official inquiry. Investigative work is addictive."',
    alternateYouDay: '9am: Source calls. 11am: Investigating fraud docs. 4pm: Story goes viral.',
    faqs: const [
      CareerFAQ(question: 'Is journalism a safe career in India?', answer: 'It is a bold career. It requires passion for truth and thick skin. Digital journalism is where the jobs are.'),
      CareerFAQ(question: 'Do I need a degree in Mass Comm?', answer: 'It helps for networking, but many great journalists have degrees in Pol Science, English, or Law.'),
      CareerFAQ(question: 'How much do news anchors earn?', answer: 'Stars earn crores, but starting salaries in mainstream TV are low (₹25k–40k/month).'),
      CareerFAQ(question: 'What is "Digital Journalism"?', answer: 'Writing/filming for websites like The Quint, NewsLaundry, or even being an independent YouTuber.'),
      CareerFAQ(question: 'Is social media a part of the job?', answer: 'Yes, building a personal brand on Twitter/X and LinkedIn is essential for modern journalists.'),
      CareerFAQ(question: 'How do I get an internship at a big news house?', answer: 'By having a blog or a strong portfolio of 5–10 well-written articles or videos.'),
      CareerFAQ(question: 'What is Investigative Journalism?', answer: 'Deep-dive reporting to uncover hidden truths, often taking months for one story.'),
      CareerFAQ(question: 'Can I work as a foreign correspondent?', answer: 'Yes, after years of experience, or by freelancing for international outlets (BBC, NYT) from India.'),
      CareerFAQ(question: 'What is the role of AI in media?', answer: 'AI writes basic sports/finance reports, but nuanced storytelling and ethics remain human-only.'),
      CareerFAQ(question: 'What are the top skills for a journalist?', answer: 'Curiosity, accuracy, networking, and the ability to work under tight deadlines.'),
    ],
  );

  static final charteredAccountant = CareerTrack(
    id: 'chartered_accountant',
    name: 'Chartered Accountant',
    emoji: '📊💼',
    trackType: 'common',
    description: 'The backbone of Indian business. High respect and great financial rewards.',
    salaryRange: '₹8–30 LPA',
    topInstitutions: [
      const GovernmentInstitution(name: 'ICAI Institute', city: 'Pan India', admissionCriteria: 'CA Foundation'),
      const GovernmentInstitution(name: 'SRCC Delhi', city: 'New Delhi', admissionCriteria: 'CUET'),
    ],
    freeCourses: [
      const FreeCourse(name: 'Foundation Basics', platform: 'ICAI', url: 'https://icai.org'),
    ],
    alumniStory: 'Meera, 27. "Clearing CA Final changed everything. Now managing ₹500 Cr audits."',
    alternateYouDay: '9am: Audit file review. 11am: Meeting with CFO. 3pm: Technical tax research.',
    faqs: const [
      CareerFAQ(question: 'How hard is the CA Final exam?', answer: 'It is one of the toughest in the world, with pass percentages often between 5–15%.'),
      CareerFAQ(question: 'Can I become a CA while doing a regular college?', answer: 'Yes, many students do B.Com along with CA. But most of the learning happens during the 3-year articleship.'),
      CareerFAQ(question: 'What is "Articleship"?', answer: 'A mandatory 3-year apprenticeship under a practicing CA to gain real-world experience.'),
      CareerFAQ(question: 'Do CAs only do taxes?', answer: 'No! They work in Auditing, Management Consulting, Corporate Finance, and even Investment Banking.'),
      CareerFAQ(question: 'What is the "Big 4"?', answer: 'The four largest global audit firms: Deloitte, PwC, EY, and KPMG. They hire thousands of CAs every year.'),
      CareerFAQ(question: 'Can I start my own practice?', answer: 'Yes, and this is where the real earning potential is long-term, by building your own client base.'),
      CareerFAQ(question: 'Is Math mandatory in Class 12 for CA?', answer: 'No, but it is highly recommended as it helps with the Foundation exams and later with finance concepts.'),
      CareerFAQ(question: 'What is the starting salary in a Big 4?', answer: 'Currently ₹8–12 LPA for freshers who clear in the first attempt.'),
      CareerFAQ(question: 'Can I go into Investment Banking after CA?', answer: 'Yes, CAs with good ranks are highly preferred in IB firms for their depth of financial knowledge.'),
      CareerFAQ(question: 'Should I do CFA along with CA?', answer: 'If you want to move into global finance/stock markets, it is a killer combination.'),
    ],
  );

  static final financeAnalyst = CareerTrack(
    id: 'finance_analyst',
    name: 'Finance Analyst',
    emoji: '📈💰',
    trackType: 'hybrid',
    description: 'Work in banking, VC, or corporate finance. Combine business acumen with data.',
    salaryRange: '₹6–35 LPA',
    topInstitutions: [
      const GovernmentInstitution(name: 'IIM Calcutta', city: 'Kolkata', admissionCriteria: 'CAT'),
      const GovernmentInstitution(name: 'NSE Academy', city: 'Mumbai', admissionCriteria: 'Entrance'),
    ],
    freeCourses: [
      const FreeCourse(name: 'Financial Markets', platform: 'Yale/Coursera', url: 'https://coursera.org'),
    ],
    alumniStory: 'Ananya, 27. "I cover the pharma sector — my reports move stock prices. Power trip!"',
    alternateYouDay: '7am: Markets open scan. 11am: Model update. 2pm: Call with management.',
    faqs: const [
      CareerFAQ(question: 'What does a Finance Analyst actually do?', answer: 'They analyze financial data to help companies (or individuals) make investment and business decisions.'),
      CareerFAQ(question: 'Is a Finance degree mandatory?', answer: 'A B.Com/BBA/Econ degree is best, but engineers who clear CFA exams also land top finance roles.'),
      CareerFAQ(question: 'What is "Investment Banking"?', answer: 'Helping companies raise money or buy other companies. High pay, very long hours (80–100/week).'),
      CareerFAQ(question: 'Is "Excel" the most important tool?', answer: 'Yes. You must be an absolute wizard at Excel for financial modeling.'),
      CareerFAQ(question: 'What is Venture Capital (VC)?', answer: 'Investing money in early-stage startups. Very exciting but competitive to get into.'),
      CareerFAQ(question: 'How do I start investing personally?', answer: 'Use apps like Zerodha/Groww to learn about Mutual Funds and Stocks. Real experience helps in interviews.'),
      CareerFAQ(question: 'What is the CFA exam?', answer: 'Chartered Financial Analyst — a global 3-level exam that is respected worldwide for investment careers.'),
      CareerFAQ(question: 'Can I work in finance with Class 12 Arts?', answer: 'Yes, if you do a graduation in Economics or Management later.'),
      CareerFAQ(question: 'What are the top finance cities in India?', answer: 'Mumbai (The Finance Capital) and Gurgaon/Bangalore for Tech-Finance.'),
      CareerFAQ(question: 'Is AI going to replace Analysts?', answer: 'AI will do the numerical crunching, but the "judgment" of whether a business is good or bad stays human.'),
    ],
  );

  static List<CareerTrack> get allTracks => [
    softwareEngineering, aiMlEngineer, techEntrepreneur,
    doctorMbbs, biotechResearcher, uxDesign,
    charteredAccountant, productManager, financeAnalyst,
    civilServices, journalismMedia, dataScientist
  ];

  static CareerTrack getTrackByTitle(String title) {
    return allTracks.firstWhere(
      (t) => t.name.toLowerCase() == title.toLowerCase() || t.id.toLowerCase() == title.replaceAll(' ', '_').toLowerCase(),
      orElse: () => softwareEngineering,
    );
  }
}
