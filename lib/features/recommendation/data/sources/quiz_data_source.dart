import '../../domain/entities/quiz_question.dart';

class QuizDataSource {
  static const List<QuizQuestion> questions = [
    // RIASEC - Realistic (R)
    QuizQuestion(
      id: 'r1',
      text: 'I like to work with tools and machinery.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_R',
    ),
    QuizQuestion(
      id: 'r2',
      text: 'I enjoy building things or assembling components.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_R',
    ),
    QuizQuestion(
      id: 'r3',
      text: 'I prefer working outdoors or with my hands.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_R',
    ),
    // RIASEC - Investigative (I)
    QuizQuestion(
      id: 'i1',
      text: 'I like to solve complex mathematical problems.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_I',
    ),
    QuizQuestion(
      id: 'i2',
      text: 'I enjoy conducting experiments and research.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_I',
    ),
    QuizQuestion(
      id: 'i3',
      text: 'I like to analyze data and find logical solutions.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_I',
    ),
    // RIASEC - Artistic (A)
    QuizQuestion(
      id: 'a1',
      text: 'I like to express myself through art, music, or writing.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_A',
    ),
    QuizQuestion(
      id: 'a2',
      text: 'I enjoy designing objects, clothes, or graphics.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_A',
    ),
    QuizQuestion(
      id: 'a3',
      text: 'I prefer work that allows for creative freedom.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_A',
    ),
    // RIASEC - Social (S)
    QuizQuestion(
      id: 's1',
      text: 'I enjoy helping others learn or grow.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_S',
    ),
    QuizQuestion(
      id: 's2',
      text: 'I like to volunteer and work with people in need.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_S',
    ),
    QuizQuestion(
      id: 's3',
      text: 'I enjoy teaching or explaining things to others.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_S',
    ),
    // RIASEC - Enterprising (E)
    QuizQuestion(
      id: 'e1',
      text: 'I like to lead groups and persuade others.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_E',
    ),
    QuizQuestion(
      id: 'e2',
      text: 'I enjoy managing projects and making decisions.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_E',
    ),
    QuizQuestion(
      id: 'e3',
      text: 'I am interested in starting my own business.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_E',
    ),
    // RIASEC - Conventional (C)
    QuizQuestion(
      id: 'c1',
      text: 'I prefer working with data, numbers, and clear rules.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_C',
    ),
    QuizQuestion(
      id: 'c2',
      text: 'I like to organize files, records, and data systems.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_C',
    ),
    QuizQuestion(
      id: 'c3',
      text: 'I enjoy following a structured routine at work.',
      options: ['Strongly Disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly Agree'],
      category: 'RIASEC_C',
    ),
  ];

  Future<List<QuizQuestion>> getQuestions() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    return questions;
  }
}
