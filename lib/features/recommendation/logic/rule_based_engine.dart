import '../domain/entities/quiz_result.dart';

class RuleBasedEngine {
  static List<String> getRecommendations(QuizResult result) {
    // Find the category with the highest score
    String topCategory = '';
    int maxScore = -1;

    result.scores.forEach((category, score) {
      if (score > maxScore) {
        maxScore = score;
        topCategory = category;
      }
    });

    switch (topCategory) {
      case 'RIASEC_R': // Realistic
        return ['Mechanical Engineer', 'Civil Engineer', 'Pilot', 'Surgeon', 'Architect'];
      case 'RIASEC_I': // Investigative
        return ['Data Scientist', 'Software Developer', 'Pharmacist', 'Research Scientist', 'Doctor'];
      case 'RIASEC_A': // Artistic
        return ['Graphic Designer', 'Writer', 'Musician', 'Actor', 'Fashion Designer'];
      case 'RIASEC_S': // Social
        return ['Teacher', 'Social Worker', 'Counselor', 'Nurse', 'Human Resources'];
      case 'RIASEC_E': // Enterprising
        return ['Entrepreneur', 'Marketing Manager', 'Lawyer', 'Sales Manager', 'Real Estate Agent'];
      case 'RIASEC_C': // Conventional
        return ['Accountant', 'Banker', 'Data Analyst', 'Secretary', 'Tax Consultant'];
      default:
        return ['Undecided', 'General Science', 'General Arts', 'Commerce'];
    }
  }
}
