import 'package:cloud_firestore/cloud_firestore.dart';

class DataSeeder {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> seedData() async {
    await seedColleges();
    await seedExams();
    await seedCourses();
    await seedScholarships();
  }

  static Future<void> seedColleges() async {
    final List<Map<String, dynamic>> colleges = [
      {'name': 'Indian Institute of Technology Bombay (IIT Bombay)', 'location': 'Powai, Mumbai', 'affiliation': 'Autonomous', 'rating': 5.0, 'website': 'https://www.iitb.ac.in', 'category': 'Engineering', 'isGovernment': true},
      {'name': 'Institute of Chemical Technology (ICT Mumbai)', 'location': 'Matunga, Mumbai', 'affiliation': 'Deemed University', 'rating': 4.8, 'website': 'https://www.ictmumbai.edu.in', 'category': 'Engineering', 'isGovernment': true},
      {'name': 'St. Xavier\'s College', 'location': 'Fort, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.7, 'website': 'https://xaviers.edu', 'category': 'Arts', 'isGovernment': false},
      {'name': 'Narsee Monjee Institute of Management Studies (NMIMS)', 'location': 'Vile Parle, Mumbai', 'affiliation': 'Deemed University', 'rating': 4.6, 'website': 'https://www.nmims.edu', 'category': 'Management', 'isGovernment': false},
      {'name': 'Veermata Jijabai Technological Institute (VJTI)', 'location': 'Matunga, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.5, 'website': 'https://vjti.ac.in', 'category': 'Engineering', 'isGovernment': true},
      {'name': 'Jamnalal Bajaj Institute of Management Studies (JBIMS)', 'location': 'Churchgate, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.7, 'website': 'https://jbims.edu', 'category': 'Management', 'isGovernment': true},
      {'name': 'K. J. Somaiya Institute of Management', 'location': 'Vidyavihar, Mumbai', 'affiliation': 'Somaiya Vidyavihar University', 'rating': 4.4, 'website': 'https://simsr.somaiya.edu', 'category': 'Management', 'isGovernment': false},
      {'name': 'Sardar Patel Institute of Technology (SPIT)', 'location': 'Andheri, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.3, 'website': 'https://www.spit.ac.in', 'category': 'Engineering', 'isGovernment': false},
      {'name': 'Dwarkadas J. Sanghvi College of Engineering (DJSCE)', 'location': 'Vile Parle, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.2, 'website': 'https://www.djsce.ac.in', 'category': 'Engineering', 'isGovernment': false},
      {'name': 'SIES School of Business Studies', 'location': 'Nerul, Navi Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.1, 'website': 'https://www.siesbs.edu.in', 'category': 'Management', 'isGovernment': false},
      {'name': 'Narsee Monjee College of Commerce and Economics', 'location': 'Vile Parle, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.5, 'website': 'https://nmcollege.in', 'category': 'Commerce', 'isGovernment': false},
      {'name': 'Mithibai College', 'location': 'Vile Parle, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.4, 'website': 'https://mithibai.ac.in', 'category': 'Arts', 'isGovernment': false},
      {'name': 'H.R. College of Commerce and Economics', 'location': 'Churchgate, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.3, 'website': 'https://www.hrcollege.edu', 'category': 'Commerce', 'isGovernment': false},
      {'name': 'Jai Hind College', 'location': 'Churchgate, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.4, 'website': 'https://www.jaihindcollege.com', 'category': 'Science', 'isGovernment': false},
      {'name': 'Ramnarain Ruia College', 'location': 'Matunga, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.3, 'website': 'https://www.ramnarainruiacollege.ac.in', 'category': 'Science', 'isGovernment': false},
      {'name': 'Sophia College for Women', 'location': 'Pedder Road, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.5, 'website': 'https://sophiacollegemumbai.com', 'category': 'Arts', 'isGovernment': false},
      {'name': 'Government Law College (GLC)', 'location': 'Churchgate, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.6, 'website': 'http://www.glcmumbai.com', 'category': 'Law', 'isGovernment': true},
      {'name': 'Seth G.S. Medical College (KEM)', 'location': 'Parel, Mumbai', 'affiliation': 'MUHS', 'rating': 4.8, 'website': 'https://www.kem.edu', 'category': 'Medical', 'isGovernment': true},
      {'name': 'Sir J. J. School of Art', 'location': 'Fort, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.7, 'website': 'http://www.sirjjschoolofart.in', 'category': 'Arts', 'isGovernment': true},
      {'name': 'Tata Institute of Social Sciences (TISS)', 'location': 'Deonar, Mumbai', 'affiliation': 'Deemed University', 'rating': 4.7, 'website': 'https://www.tiss.edu', 'category': 'Social Work', 'isGovernment': true},
      {'name': 'R.A. Podar College of Commerce and Economics', 'location': 'Matunga, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.4, 'website': 'https://www.rapodar.ac.in', 'category': 'Commerce', 'isGovernment': false},
      {'name': 'Kishinchand Chellaram College (KC College)', 'location': 'Churchgate, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.2, 'website': 'https://www.kccollege.edu.in', 'category': 'Science', 'isGovernment': false},
      {'name': 'Elphinstone College', 'location': 'Fort, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.1, 'website': 'http://www.elphinstone.ac.in', 'category': 'Arts', 'isGovernment': true},
      {'name': 'D. G. Ruparel College', 'location': 'Matunga, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.0, 'website': 'https://www.ruparel.edu', 'category': 'Science', 'isGovernment': false},
      {'name': 'N. L. Dalmia Institute of Management', 'location': 'Mira Road, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.1, 'website': 'https://www.nldalmia.in', 'category': 'Management', 'isGovernment': false},
      {'name': 'Chetana\'s R.K. Institute of Management', 'location': 'Bandra, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.0, 'website': 'https://www.crkimr.in', 'category': 'Management', 'isGovernment': false},
      {'name': 'IES Management College and Research Centre', 'location': 'Bandra, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.0, 'website': 'https://www.ies.edu/management', 'category': 'Management', 'isGovernment': false},
      {'name': 'Kohinoor Business School', 'location': 'Kurla, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 3.9, 'website': 'https://www.kbs.ac.in', 'category': 'Management', 'isGovernment': false},
      {'name': 'Lala Lajpat Rai Institute of Management', 'location': 'Mahalaxmi, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 3.9, 'website': 'https://www.llim.edu', 'category': 'Management', 'isGovernment': false},
      {'name': 'Sasmira\'s Institute of Management Studies', 'location': 'Worli, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 3.8, 'website': 'https://www.simsr.edu.in', 'category': 'Management', 'isGovernment': false},
      {'name': 'Vidyalankar Institute of Technology (VIT)', 'location': 'Wadala, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.0, 'website': 'https://vit.edu.in', 'category': 'Engineering', 'isGovernment': false},
      {'name': 'Bhavan\'s College', 'location': 'Andheri, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 3.9, 'website': 'http://bhavans.ac.in', 'category': 'Science', 'isGovernment': false},
      {'name': 'Sathaye College', 'location': 'Vile Parle, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.0, 'website': 'https://www.sathayecollege.edu.in', 'category': 'Arts', 'isGovernment': false},
      {'name': 'University of Mumbai', 'location': 'Kalina, Mumbai', 'affiliation': 'State University', 'rating': 4.2, 'website': 'https://mu.ac.in', 'category': 'Science', 'isGovernment': true},
      {'name': 'KJ Somaiya College of Science & Commerce', 'location': 'Vidyavihar, Mumbai', 'affiliation': 'Somaiya Vidyavihar University', 'rating': 4.1, 'website': 'https://kjssc.somaiya.edu', 'category': 'Science', 'isGovernment': false},
      {'name': 'Ramniranjan Jhunjhunwala College', 'location': 'Ghatkopar, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.0, 'website': 'https://www.rjcollege.edu.in', 'category': 'Science', 'isGovernment': false},
      {'name': 'Nagindas Khandwala College', 'location': 'Malad, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.1, 'website': 'https://www.nkc.ac.in', 'category': 'Commerce', 'isGovernment': false},
      {'name': 'Rizvi Institute of Management Studies', 'location': 'Bandra, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 3.8, 'website': 'https://www.rizvimanagement.edu.in', 'category': 'Management', 'isGovernment': false},
      {'name': 'GNVS Institute of Management', 'location': 'Sion, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 3.7, 'website': 'https://gnvsiom.org', 'category': 'Management', 'isGovernment': false},
      {'name': 'Xavier Institute of Management & Research (XIMR)', 'location': 'Fort, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 3.9, 'website': 'http://www.ximr.ac.in', 'category': 'Management', 'isGovernment': false},
      {'name': 'Pravin Gandhi College of Law', 'location': 'Vile Parle, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.0, 'website': 'https://www.pgcl.ac.in', 'category': 'Law', 'isGovernment': false},
      {'name': 'SIMSREE', 'location': 'Churchgate, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.4, 'website': 'https://simsree.org', 'category': 'Management', 'isGovernment': true},
      {'name': 'K.P.B. Hinduja College of Commerce', 'location': 'Charni Road, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.0, 'website': 'https://hindujacollege.com', 'category': 'Commerce', 'isGovernment': false},
      {'name': 'Dr. D.Y. Patil University', 'location': 'Nerul, Navi Mumbai', 'affiliation': 'Deemed University', 'rating': 4.2, 'website': 'http://www.dypatil.edu', 'category': 'Medical', 'isGovernment': false},
      {'name': 'B.K. Birla College of Arts, Science and Commerce', 'location': 'Kalyan, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.0, 'website': 'https://www.bkbirlacollegekalyan.com', 'category': 'Arts', 'isGovernment': false},
      {'name': 'Royal College of Science, Arts and Commerce', 'location': 'Mira Road, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 3.9, 'website': 'https://royalcollege.edu.in', 'category': 'Science', 'isGovernment': false},
      {'name': 'Siddharth College of Arts Science and Commerce', 'location': 'Fort, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 3.8, 'website': 'http://siddharthcollege.com', 'category': 'Arts', 'isGovernment': false},
      {'name': 'R. D. National College', 'location': 'Bandra, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.0, 'website': 'https://rdnational.ac.in', 'category': 'Science', 'isGovernment': false},
      {'name': 'Mulund College of Commerce', 'location': 'Mulund, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.1, 'website': 'https://mccmulund.ac.in', 'category': 'Commerce', 'isGovernment': false},
      {'name': 'VES Institute of Management Studies (VESIM)', 'location': 'Chembur, Mumbai', 'affiliation': 'University of Mumbai', 'rating': 4.0, 'website': 'https://vesim.ves.ac.in', 'category': 'Management', 'isGovernment': false},
    ];

    final collection = _firestore.collection('colleges');
    for (var college in colleges) {
      final existing = await collection.where('name', isEqualTo: college['name']).get();
      if (existing.docs.isEmpty) {
        await collection.add(college);
      } else {
        // Update existing with category and isGovernment
        await collection.doc(existing.docs.first.id).update({
          'category': college['category'],
          'isGovernment': college['isGovernment'],
        });
      }
    }
  }

  static Future<void> seedExams() async {
    final List<Map<String, dynamic>> exams = [
      {'name': 'MAH-MBA/MMS CET 2025 (Registration)', 'description': 'Common Entrance Test for MBA/MMS in Maharashtra.', 'date': Timestamp.fromDate(DateTime(2025, 1, 15)), 'category': 'Management', 'websiteUrl': 'https://cetcell.mahacet.org'},
      {'name': 'MHT CET 2025 (Registration)', 'description': 'Registration for Engineering and Pharmacy CET.', 'date': Timestamp.fromDate(DateTime(2025, 1, 31)), 'category': 'Engineering', 'websiteUrl': 'https://cetcell.mahacet.org'},
      {'name': 'MH CET Law 2025 (5-year LLB Registration)', 'description': 'Registration for 5-year Integrated LLB program.', 'date': Timestamp.fromDate(DateTime(2025, 1, 3)), 'category': 'Law', 'websiteUrl': 'https://cetcell.mahacet.org'},
      {'name': 'MAH MCA CET 2025 (Registration)', 'description': 'Registration for Masters in Computer Applications.', 'date': Timestamp.fromDate(DateTime(2025, 1, 20)), 'category': 'Technical', 'websiteUrl': 'https://cetcell.mahacet.org'},
      {'name': 'MHT CET 2025 (Late Registration)', 'description': 'Late registration period with extra fee.', 'date': Timestamp.fromDate(DateTime(2025, 2, 27)), 'category': 'Engineering', 'websiteUrl': 'https://cetcell.mahacet.org'},
      {'name': 'MAH-M.Ed-CET 2025', 'description': 'CET for Master of Education.', 'date': Timestamp.fromDate(DateTime(2025, 3, 16)), 'category': 'Education', 'websiteUrl': 'https://cetcell.mahacet.org'},
      {'name': 'MAH-LLB-3 Year-CET 2025', 'description': 'CET for 3-year LLB program.', 'date': Timestamp.fromDate(DateTime(2025, 3, 20)), 'category': 'Law', 'websiteUrl': 'https://cetcell.mahacet.org'},
      {'name': 'MAH-MCA CET-2025 (Exam)', 'description': 'Entrance exam for MCA.', 'date': Timestamp.fromDate(DateTime(2025, 3, 23)), 'category': 'Technical', 'websiteUrl': 'https://cetcell.mahacet.org'},
      {'name': 'MAH-B.Ed CET-2025', 'description': 'CET for Bachelor of Education.', 'date': Timestamp.fromDate(DateTime(2025, 3, 25)), 'category': 'Education', 'websiteUrl': 'https://cetcell.mahacet.org'},
      {'name': 'MAH-MBA/MMS CET 2025 (Exam)', 'description': 'Main entrance exam for MBA/MMS.', 'date': Timestamp.fromDate(DateTime(2025, 4, 1)), 'category': 'Management', 'websiteUrl': 'https://cetcell.mahacet.org'},
      {'name': 'MHT CET 2025 (Pharmacy - PCB Group)', 'description': 'CET for Pharmacy courses.', 'date': Timestamp.fromDate(DateTime(2025, 4, 9)), 'category': 'Medical', 'websiteUrl': 'https://cetcell.mahacet.org'},
      {'name': 'MHT CET 2025 (Engineering - PCM Group)', 'description': 'CET for Engineering courses.', 'date': Timestamp.fromDate(DateTime(2025, 4, 19)), 'category': 'Engineering', 'websiteUrl': 'https://cetcell.mahacet.org'},
      {'name': 'MH CET Law 2025 (3-year LLB)', 'description': 'Entrance exam for 3-year LLB.', 'date': Timestamp.fromDate(DateTime(2025, 5, 3)), 'category': 'Law', 'websiteUrl': 'https://cetcell.mahacet.org'},
    ];

    final collection = _firestore.collection('exams');
    for (var exam in exams) {
      final existing = await collection.where('name', isEqualTo: exam['name']).get();
      if (existing.docs.isEmpty) {
        await collection.add(exam);
      } else {
        await collection.doc(existing.docs.first.id).update({'category': exam['category']});
      }
    }
  }

  static Future<void> seedCourses() async {
    final List<Map<String, dynamic>> courses = [
      {
        'name': 'B.Tech / B.E. (Engineering)',
        'description': 'Undergraduate degree in various engineering branches like CS, Mechanical, Civil, etc.',
        'duration': '4 Years',
        'eligibility': '12th Science (PCM) + MHT CET / JEE Main',
        'averageSalary': '₹4 - 12 LPA',
        'category': 'Engineering',
      },
      {
        'name': 'MBBS (Bachelor of Medicine, Bachelor of Surgery)',
        'description': 'Professional degree for medical practitioners.',
        'duration': '5.5 Years (including internship)',
        'eligibility': '12th Science (PCB) + NEET UG',
        'averageSalary': '₹6 - 15 LPA',
        'category': 'Medical',
      },
      {
        'name': 'B.Com (Bachelor of Commerce)',
        'description': 'Fundamental degree for careers in accounting, finance, and banking.',
        'duration': '3 Years',
        'eligibility': '12th Commerce / Any Stream',
        'averageSalary': '₹2 - 5 LPA',
        'category': 'Commerce',
      },
      {
        'name': 'BMS / BBA (Management)',
        'description': 'Foundational courses for business administration and management roles.',
        'duration': '3 Years',
        'eligibility': '12th Any Stream',
        'averageSalary': '₹3 - 7 LPA',
        'category': 'Management',
      },
      {
        'name': 'LLB (Bachelor of Laws)',
        'description': 'Undergraduate degree for legal studies and law practice.',
        'duration': '5 Years (Integrated) / 3 Years (After Graduation)',
        'eligibility': '12th Any Stream + MH CET Law',
        'averageSalary': '₹3 - 10 LPA',
        'category': 'Law',
      },
      {
        'name': 'B.Arch (Bachelor of Architecture)',
        'description': 'Professional degree for aspiring architects.',
        'duration': '5 Years',
        'eligibility': '12th Science (PCM) + NATA / JEE Paper 2',
        'averageSalary': '₹3 - 8 LPA',
        'category': 'Engineering',
      },
      {
        'name': 'BCA / B.Sc IT (Information Technology)',
        'description': 'Degrees focused on computer applications and technical software skills.',
        'duration': '3 Years',
        'eligibility': '12th Any Stream (Maths preferred)',
        'averageSalary': '₹3 - 6 LPA',
        'category': 'Technical', // Changed from Engineering to Technical for better fit
      },
      {
        'name': 'B.Pharm (Bachelor of Pharmacy)',
        'description': 'Degree in pharmaceutical sciences and medical drug studies.',
        'duration': '4 Years',
        'eligibility': '12th Science (PCB/PCM) + MHT CET',
        'averageSalary': '₹2.5 - 5 LPA',
        'category': 'Medical',
      },
      {
        'name': 'B.Des (Bachelor of Design)',
        'description': 'Undergraduate degree for various design specializations like Fashion, Interior, Graphic.',
        'duration': '4 Years',
        'eligibility': '12th Any Stream + UCEED / NID DAT',
        'averageSalary': '₹4 - 9 LPA',
        'category': 'Arts',
      },
      {
        'name': 'B.A. in Psychology / Economics / Arts',
        'description': 'Liberal arts degrees offering deep insights into human behavior and societal structures.',
        'duration': '3 Years',
        'eligibility': '12th Any Stream',
        'averageSalary': '₹2 - 5 LPA',
        'category': 'Arts',
      },
    ];

    final collection = _firestore.collection('courses');
    for (var course in courses) {
      final existing = await collection.where('name', isEqualTo: course['name']).get();
      if (existing.docs.isEmpty) {
        await collection.add(course);
      } else {
        await collection.doc(existing.docs.first.id).update({'category': course['category']});
      }
    }
  }

  static Future<void> seedScholarships() async {
    final List<Map<String, dynamic>> scholarships = [
      {
        'title': 'Rajarshi Chhatrapati Shahu Maharaj Fee Reimbursement',
        'provider': 'MahaDBT (Maharashtra Govt)',
        'amount': '50% - 100% Tuition Fee',
        'eligibility': 'EBC Students, Income 8LPA or less',
        'deadline': 'March 31, 2025',
        'applyUrl': 'https://mahadbt.maharashtra.gov.in',
        'category': 'EBC',
      },
      {
        'title': 'Post-Matric Scholarship for SC Students',
        'provider': 'Department of Social Justice',
        'amount': 'Full Tuition Fee + Maintenance Allowance',
        'eligibility': 'Scheduled Caste Students',
        'deadline': 'March 31, 2025',
        'applyUrl': 'https://mahadbt.maharashtra.gov.in',
        'category': 'SC/ST',
      },
      {
        'title': 'Dr. Panjabrao Deshmukh Hostel Maintenance Allowance',
        'provider': 'DTE Maharashtra',
        'amount': '₹30,000 per year',
        'eligibility': 'Children of Registered Laborers / Alpon Bhu-Dharak',
        'deadline': 'March 31, 2025',
        'applyUrl': 'https://mahadbt.maharashtra.gov.in',
        'category': 'Merit-based',
      },
      {
        'title': 'Narotam Sekhsaria Scholarship',
        'provider': 'Narotam Sekhsaria Foundation',
        'amount': 'Up to ₹20 Lakhs (Interest-free loan)',
        'eligibility': 'Post-graduate students with consistent academic excellence',
        'deadline': 'March 15, 2025',
        'applyUrl': 'https://pg.nsfoundation.co.in',
        'category': 'Merit-based',
      },
      {
        'title': 'State Government Open Merit Scholarship',
        'provider': 'Directorate of Higher Education',
        'amount': '₹1,000 per year',
        'eligibility': 'General category, 60% or more in 12th',
        'deadline': 'March 31, 2025',
        'applyUrl': 'https://mahadbt.maharashtra.gov.in',
        'category': 'Merit-based',
      },
    ];

    final collection = _firestore.collection('scholarships');
    for (var scholarship in scholarships) {
      final existing = await collection.where('title', isEqualTo: scholarship['title']).get();
      if (existing.docs.isEmpty) {
        await collection.add(scholarship);
      }
    }
  }
}
