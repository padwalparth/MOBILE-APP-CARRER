import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ai_career_guide/core/services/supabase_service.dart';

enum SeedErrorCategory {
  none,
  permissionDenied,
  authProtected, // Foreign key to auth.users
  duplicate,
  other
}

class SeedResult {
  final bool success;
  final String? error;
  final SeedErrorCategory category;

  SeedResult({required this.success, this.error, this.category = SeedErrorCategory.none});
}

class DataSeeder {
  static SupabaseClient get _db => SupabaseService.client;

  static Future<Map<String, SeedResult>> seedData() async {
    final results = <String, SeedResult>{};
    
    results['colleges'] = await _runStep('Colleges', seedColleges);
    results['exams'] = await _runStep('Exams', seedExams);
    results['courses'] = await _runStep('Courses', seedCourses);
    results['scholarships'] = await _runStep('Scholarships', seedScholarships);
    results['students'] = await _runStep('Students', seedStudents);
    results['counselors'] = await _runStep('Counselors', seedCounselors);
    results['reviews'] = await _runStep('Reviews', seedReviews);
    results['chat_sessions'] = await _runStep('ChatSessions', seedChatSessions);
    results['security_logs'] = await _runStep('SecurityLogs', seedSecurityLogs);
    
    return results;
  }

  static Future<SeedResult> _runStep(String name, Future<void> Function() step) async {
    try {
      print('DEBUG: Seeding $name...');
      await step();
      return SeedResult(success: true);
    } catch (e) {
      print('DEBUG: Seeding $name failed: $e');
      final errStr = e.toString();
      
      SeedErrorCategory category = SeedErrorCategory.other;
      if (errStr.contains('42P17')) category = SeedErrorCategory.permissionDenied;
      if (errStr.contains('23503')) category = SeedErrorCategory.authProtected;
      if (errStr.contains('42501')) category = SeedErrorCategory.permissionDenied;
      
      return SeedResult(
        success: false, 
        error: errStr.split(':').last.trim(), 
        category: category
      );
    }
  }

  static Future<void> provisionUser(String userId, String email, String role) async {
    await _db.from('users').upsert({
      'id': userId,
      'email': email,
      'name': 'Test $role Account',
      'role': role,
      'has_completed_onboarding': true,
      'updated_at': DateTime.now().toIso8601String(),
    }, onConflict: 'id');
  }

  static Future<void> seedColleges() async {
    final colleges = [
      // MAHARASHTRA ENGINEERING (15)
      {'name': 'IIT Bombay', 'location': 'Powai, Mumbai', 'affiliation': 'IIT Council', 'rating': 5.0, 'website': 'https://www.iitb.ac.in', 'category': 'Engineering', 'is_government': true},
      {'name': 'VJTI Mumbai', 'location': 'Matunga, Mumbai', 'affiliation': 'Mumbai University', 'rating': 4.6, 'website': 'https://vjti.ac.in', 'category': 'Engineering', 'is_government': true},
      {'name': 'ICT Mumbai', 'location': 'Matunga, Mumbai', 'affiliation': 'Deemed', 'rating': 4.8, 'website': 'https://www.ictmumbai.edu.in', 'category': 'Engineering', 'is_government': true},
      {'name': 'SPIT Mumbai', 'location': 'Andheri, Mumbai', 'affiliation': 'Mumbai University', 'rating': 4.4, 'website': 'https://www.spit.ac.in', 'category': 'Engineering', 'is_government': false},
      {'name': 'DJ Sanghvi Mumbai', 'location': 'Vile Parle, Mumbai', 'affiliation': 'Mumbai University', 'rating': 4.3, 'website': 'https://www.djsce.ac.in', 'category': 'Engineering', 'is_government': false},
      {'name': 'COEP Technological University', 'location': 'Pune', 'affiliation': 'Statutory', 'rating': 4.7, 'website': 'https://www.coep.org.in', 'category': 'Engineering', 'is_government': true},
      {'name': 'PICT Pune', 'location': 'Dhankawadi, Pune', 'affiliation': 'SPPU', 'rating': 4.5, 'website': 'https://pict.edu', 'category': 'Engineering', 'is_government': false},
      {'name': 'VIT Pune', 'location': 'Bibwewadi, Pune', 'affiliation': 'SPPU', 'rating': 4.3, 'website': 'https://www.vit.edu', 'category': 'Engineering', 'is_government': false},
      {'name': 'MIT WPU Pune', 'location': 'Kothrud, Pune', 'affiliation': 'Private', 'rating': 4.2, 'website': 'https://mitwpu.edu.in', 'category': 'Engineering', 'is_government': false},
      {'name': 'VNIT Nagpur', 'location': 'Nagpur', 'affiliation': 'NIT Council', 'rating': 4.6, 'website': 'https://vnit.ac.in', 'category': 'Engineering', 'is_government': true},
      {'name': 'Walchand College of Engineering', 'location': 'Sangli', 'affiliation': 'Shivaji University', 'rating': 4.4, 'website': 'http://www.walchandsangli.ac.in', 'category': 'Engineering', 'is_government': true},
      {'name': 'SGGS Nanded', 'location': 'Nanded', 'affiliation': 'SRTMU', 'rating': 4.3, 'website': 'https://sggs.ac.in', 'category': 'Engineering', 'is_government': true},
      {'name': 'Thadomal Shahani Mumbai', 'location': 'Bandra, Mumbai', 'affiliation': 'Mumbai University', 'rating': 4.2, 'website': 'https://tsec.edu', 'category': 'Engineering', 'is_government': false},
      {'name': 'Fr. Agnel Vashi', 'location': 'Navi Mumbai', 'affiliation': 'Mumbai University', 'rating': 4.2, 'website': 'https://www.fcrit.ac.in', 'category': 'Engineering', 'is_government': false},
      {'name': 'GCOE Amravati', 'location': 'Amravati', 'affiliation': 'Amravati University', 'rating': 4.1, 'website': 'https://gcoea.ac.in', 'category': 'Engineering', 'is_government': true},

      // MAHARASHTRA MEDICAL (12)
      {'name': 'Seth GS Medical College (KEM)', 'location': 'Parel, Mumbai', 'affiliation': 'MUHS', 'rating': 4.9, 'website': 'https://www.kem.edu', 'category': 'Medical', 'is_government': true},
      {'name': 'Grant Medical College (JJ)', 'location': 'Byculla, Mumbai', 'affiliation': 'MUHS', 'rating': 4.8, 'website': 'https://ggmcjjh.com', 'category': 'Medical', 'is_government': true},
      {'name': 'LTMMC Sion', 'location': 'Sion, Mumbai', 'affiliation': 'MUHS', 'rating': 4.7, 'website': 'https://ltmgh.com', 'category': 'Medical', 'is_government': true},
      {'name': 'TNMC Nair', 'location': 'Mumbai Central', 'affiliation': 'MUHS', 'rating': 4.7, 'website': 'https://tnmcnair.edu.in', 'category': 'Medical', 'is_government': true},
      {'name': 'BJ Government Medical College', 'location': 'Pune', 'affiliation': 'MUHS', 'rating': 4.7, 'website': 'https://bjmc.edu.in', 'category': 'Medical', 'is_government': true},
      {'name': 'AFMC Pune', 'location': 'Pune', 'affiliation': 'Statutory', 'rating': 5.0, 'website': 'https://afmc.nic.in', 'category': 'Medical', 'is_government': true},
      {'name': 'GMC Nagpur', 'location': 'Nagpur', 'affiliation': 'MUHS', 'rating': 4.6, 'website': 'https://gmcnagpur.gov.in', 'category': 'Medical', 'is_government': true},
      {'name': 'IGMCH Nagpur', 'location': 'Nagpur', 'affiliation': 'MUHS', 'rating': 4.5, 'website': 'https://igmcnagpur.com', 'category': 'Medical', 'is_government': true},
      {'name': 'GMC Aurangabad', 'location': 'Aurangabad', 'affiliation': 'MUHS', 'rating': 4.4, 'website': 'https://gmcaurangabad.com', 'category': 'Medical', 'is_government': true},
      {'name': 'MGIMS Wardha', 'location': 'Wardha', 'affiliation': 'MUHS', 'rating': 4.6, 'website': 'https://www.mgims.ac.in', 'category': 'Medical', 'is_government': false},
      {'name': 'HBTMC Cooper', 'location': 'Juhu, Mumbai', 'affiliation': 'MUHS', 'rating': 4.4, 'website': 'https://hbtmc.edu.in', 'category': 'Medical', 'is_government': true},
      {'name': 'GMC Miraj', 'location': 'Miraj', 'affiliation': 'MUHS', 'rating': 4.3, 'website': 'https://gmcmiraj.edu.in', 'category': 'Medical', 'is_government': true},

      // MAHARASHTRA LAW (6)
      {'name': 'GLC Mumbai', 'location': 'Churchgate, Mumbai', 'affiliation': 'Mumbai University', 'rating': 4.7, 'website': 'http://www.glcmumbai.com', 'category': 'Law', 'is_government': true},
      {'name': 'MNLU Mumbai', 'location': 'Powai, Mumbai', 'affiliation': 'MNLU Council', 'rating': 4.6, 'website': 'https://mnlumumbai.edu.in', 'category': 'Law', 'is_government': true},
      {'name': 'MNLU Nagpur', 'location': 'Nagpur', 'affiliation': 'MNLU Council', 'rating': 4.5, 'website': 'https://nlunagpur.ac.in', 'category': 'Law', 'is_government': true},
      {'name': 'ILS Law College Pune', 'location': 'Pune', 'affiliation': 'SPPU', 'rating': 4.8, 'website': 'https://ilslaw.edu', 'category': 'Law', 'is_government': false},
      {'name': 'Symbiosis Law School Pune', 'location': 'Pune', 'affiliation': 'Symbiosis', 'rating': 4.7, 'website': 'https://www.slspune.edu.in', 'category': 'Law', 'is_government': false},
      {'name': 'New Law College Pune', 'location': 'Pune', 'affiliation': 'BVDU', 'rating': 4.3, 'website': 'https://nlcpune.bharatividyapeeth.edu', 'category': 'Law', 'is_government': false},

      // MAHARASHTRA MANAGEMENT (8)
      {'name': 'JBIMS Mumbai', 'location': 'Churchgate, Mumbai', 'affiliation': 'Mumbai University', 'rating': 4.9, 'website': 'https://jbims.edu', 'category': 'Management', 'is_government': true},
      {'name': 'SPJIMR Mumbai', 'location': 'Andheri, Mumbai', 'affiliation': 'Private', 'rating': 4.8, 'website': 'https://www.spjimr.org', 'category': 'Management', 'is_government': false},
      {'name': 'NMIMS Mumbai', 'location': 'Vile Parle, Mumbai', 'affiliation': 'Deemed', 'rating': 4.7, 'website': 'https://www.nmims.edu', 'category': 'Management', 'is_government': false},
      {'name': 'SIBM Pune', 'location': 'Lavale, Pune', 'affiliation': 'Symbiosis', 'rating': 4.8, 'website': 'https://www.sibmpune.edu.in', 'category': 'Management', 'is_government': false},
      {'name': 'SCMHRD Pune', 'location': 'Hinjewadi, Pune', 'affiliation': 'Symbiosis', 'rating': 4.6, 'website': 'https://www.scmhrd.edu', 'category': 'Management', 'is_government': false},
      {'name': 'PUMBA Pune', 'location': 'Pune', 'affiliation': 'SPPU', 'rating': 4.4, 'website': 'https://pumba.in', 'category': 'Management', 'is_government': true},
      {'name': 'TISS Mumbai', 'location': 'Deonar, Mumbai', 'affiliation': 'Deemed', 'rating': 4.9, 'website': 'https://tiss.edu', 'category': 'Management', 'is_government': true},
      {'name': 'IIM Mumbai (NITIE)', 'location': 'Powai, Mumbai', 'affiliation': 'IIM Council', 'rating': 4.8, 'website': 'https://iimmumbai.ac.in', 'category': 'Management', 'is_government': true},

      // MAHARASHTRA ARTS/SCI/COMM (9)
      {'name': 'St. Xavier\'s Mumbai', 'location': 'Fort, Mumbai', 'affiliation': 'Mumbai University', 'rating': 4.8, 'website': 'https://xaviers.edu', 'category': 'Arts', 'is_government': false},
      {'name': 'Fergusson College Pune', 'location': 'Pune', 'affiliation': 'SPPU', 'rating': 4.7, 'website': 'https://www.fergusson.edu', 'category': 'Science', 'is_government': false},
      {'name': 'HR College Mumbai', 'location': 'Churchgate, Mumbai', 'affiliation': 'HSNCU', 'rating': 4.7, 'website': 'https://hrcollege.edu', 'category': 'Commerce', 'is_government': false},
      {'name': 'RA Podar College Mumbai', 'location': 'Matunga, Mumbai', 'affiliation': 'Mumbai University', 'rating': 4.6, 'website': 'https://www.rapodar.ac.in', 'category': 'Commerce', 'is_government': true},
      {'name': 'Jai Hind College Mumbai', 'location': 'Churchgate, Mumbai', 'affiliation': 'Mumbai University', 'rating': 4.6, 'website': 'https://www.jaihindcollege.com', 'category': 'Arts', 'is_government': false},
      {'name': 'Mithibai College Mumbai', 'location': 'Vile Parle, Mumbai', 'affiliation': 'Mumbai University', 'rating': 4.5, 'website': 'https://mithibai.ac.in', 'category': 'Science', 'is_government': false},
      {'name': 'Wilson College Mumbai', 'location': 'Girgaon, Mumbai', 'affiliation': 'Mumbai University', 'rating': 4.4, 'website': 'https://wilsoncollege.edu', 'category': 'Science', 'is_government': false},
      {'name': 'Sophia College for Women', 'location': 'Breach Candy, Mumbai', 'affiliation': 'Mumbai University', 'rating': 4.6, 'website': 'https://sophiacollegemumbai.com', 'category': 'Arts', 'is_government': false},
      {'name': 'Elphinstone College Mumbai', 'location': 'Fort, Mumbai', 'affiliation': 'Dr. Ambedkar University', 'rating': 4.3, 'website': 'https://elphinstonecollege.ac.in', 'category': 'Arts', 'is_government': true},
    ];

    for (var college in colleges) {
      await _db.from('colleges').upsert(college, onConflict: 'name');
    }
    print('DEBUG: Seeding complete for Maharashtra colleges.');
  }

  static Future<void> seedExams() async {
    final exams = [
      {'name': 'MHT CET 2025', 'description': 'Main entrance for Maharashtra Engineering & Pharmacy.', 'exam_date': '2025-04-16T00:00:00.000Z', 'category': 'Engineering', 'website_url': 'https://cetcell.mahacet.org'},
      {'name': 'MAH-MBA/MMS CET 2025', 'description': 'Entrance for MBA colleges in Maharashtra.', 'exam_date': '2025-03-09T00:00:00.000Z', 'category': 'Management', 'website_url': 'https://cetcell.mahacet.org'},
      {'name': 'MH CET Law (5-year) 2025', 'description': 'Entrance for Integrated Law.', 'exam_date': '2025-05-03T00:00:00.000Z', 'category': 'Law', 'website_url': 'https://cetcell.mahacet.org'},
      {'name': 'NEET UG 2025', 'description': 'Med entrance for Maharashtra State Quota.', 'exam_date': '2025-05-04T00:00:00.000Z', 'category': 'Medical', 'website_url': 'https://neet.nta.nic.in'},
      {'name': 'JEE Advanced 2025', 'description': 'For IIT Bombay admissions.', 'exam_date': '2025-06-01T00:00:00.000Z', 'category': 'Engineering', 'website_url': 'https://jeeadv.ac.in'},
    ];
    for (var exam in exams) {
      await _db.from('exams').upsert(exam, onConflict: 'name');
    }
  }

  static Future<void> seedCourses() async {
    final courses = [
      {'name': 'B.E. Computer Engineering', 'description': 'Traditional engineering track.', 'duration': '4 Years', 'eligibility': 'MHT CET / JEE', 'average_salary': '₹8 - 25 LPA', 'average_salary_value': 12, 'stream': 'Science', 'career_track': 'Engineering'},
      {'name': 'MBBS', 'description': 'Medical degree.', 'duration': '5.5 Years', 'eligibility': 'NEET UG', 'average_salary': '₹10 - 20 LPA', 'average_salary_value': 15, 'stream': 'Science', 'career_track': 'Medical'},
      {'name': 'MMS (MBA)', 'description': 'Maharashtra state management degree.', 'duration': '2 Years', 'eligibility': 'MAH-CET / CAT', 'average_salary': '₹10 - 45 LPA', 'average_salary_value': 18, 'stream': 'Commerce', 'career_track': 'Management'},
      {'name': 'B.A. LL.B', 'description': 'Law degree.', 'duration': '5 Years', 'eligibility': 'MH-CET Law', 'average_salary': '₹5 - 15 LPA', 'average_salary_value': 8, 'stream': 'Arts', 'career_track': 'Law'},
    ];
    for (var course in courses) {
      await _db.from('courses').upsert(course, onConflict: 'name');
    }
  }

  static Future<void> seedScholarships() async {
    final scholarships = [
      {'title': 'MahaDBT EBC Scholarship', 'provider': 'Maharashtra Gov', 'amount': '50% Fee Waiver', 'eligibility': 'Income < 8L', 'deadline': 'March 31, 2025', 'apply_url': 'https://mahadbt.maharashtra.gov.in', 'category': 'State'},
      {'title': 'Panjabrao Deshmukh Hostel Allowance', 'provider': 'DTE Maharashtra', 'amount': '₹30,000/yr', 'eligibility': 'Hostelites from rural areas', 'deadline': 'March 31, 2025', 'apply_url': 'https://mahadbt.maharashtra.gov.in', 'category': 'Welfare'},
    ];
    for (var s in scholarships) {
      await _db.from('scholarships').upsert(s, onConflict: 'title');
    }
  }

  static Future<void> seedStudents() async {
    final students = [
      {'id': 'std_001', 'name': 'Parth Padwal', 'email': 'parth@student.com', 'role': 'student', 'has_completed_onboarding': true},
      {'id': 'std_002', 'name': 'Rushil Yadav', 'email': 'rushil@student.com', 'role': 'student', 'has_completed_onboarding': true},
      {'id': 'std_003', 'name': 'Aditya Sharma', 'email': 'aditya@student.com', 'role': 'student', 'has_completed_onboarding': true},
      {'id': 'std_004', 'name': 'Sneha Patil', 'email': 'sneha@student.com', 'role': 'student', 'has_completed_onboarding': true},
      {'id': 'std_005', 'name': 'Rahul Deshmukh', 'email': 'rahul@student.com', 'role': 'student', 'has_completed_onboarding': true},
    ];
    for (var s in students) {
      await _db.from('users').upsert(s, onConflict: 'id');
    }
    print('DEBUG: Seeded ${students.length} students.');
  }

  static Future<void> seedCounselors() async {
    final counselors = [
      {'id': 'cns_001', 'name': 'Lead Counselor', 'email': 'counselor@careerguide.com', 'role': 'counselor', 'specialization': 'Career Discovery', 'rating': 5.0, 'review_count': 120, 'experience': 10, 'has_completed_onboarding': true},
      {'id': 'master_admin_id', 'name': 'Master Admin', 'email': 'admin@careerguide.com', 'role': 'admin', 'has_completed_onboarding': true},
    ];
    for (var c in counselors) {
      await _db.from('users').upsert(c, onConflict: 'id');
    }
    print('DEBUG: Seeded ${counselors.length} secondary accounts.');
  }

  static Future<void> seedReviews() async {}
  static Future<void> seedChatSessions() async {}
  static Future<void> seedSecurityLogs() async {}
}
