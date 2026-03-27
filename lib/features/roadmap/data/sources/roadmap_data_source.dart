import '../models/milestone_model.dart';

class RoadmapDataSource {
  Future<List<MilestoneModel>> getRoadmap(String careerPath) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    switch (careerPath.toLowerCase()) {
      case 'software engineer':
      case 'technical architect':
      case 'data scientist':
        return _softwareEngineerRoadmap;
      case 'pilot':
      case 'mechanical engineer':
        return _mechanicalEngineerRoadmap;
      case 'graphic designer':
      case 'writer':
        return _creativeRoadmap;
      case 'doctor':
      case 'surgeon':
        return _medicalRoadmap;
      default:
        return _generalRoadmap;
    }
  }

  final List<MilestoneModel> _softwareEngineerRoadmap = [
    const MilestoneModel(id: '1', title: 'Learn Basics', description: 'Master programming fundamentals.', status: 'completed', progress: 1.0, requiredSkills: ['Logic', 'Python/Java']),
    const MilestoneModel(id: '2', title: 'Data Structures', description: 'Understand algorithms.', status: 'in-progress', progress: 0.4, requiredSkills: ['Arrays', 'Linked Lists', 'Big O']),
    const MilestoneModel(id: '3', title: 'Web Development', description: 'Frontend and backend basics.', status: 'locked', progress: 0.0, requiredSkills: ['HTML', 'CSS', 'React']),
    const MilestoneModel(id: '4', title: 'Database', description: 'Relational and NoSQL.', status: 'locked', progress: 0.0, requiredSkills: ['SQL', 'MongoDB', 'Indexing']),
    const MilestoneModel(id: '5', title: 'Build Projects', description: 'Real-world applications.', status: 'locked', progress: 0.0, requiredSkills: ['Git', 'Docker', 'AWS']),
  ];

  final List<MilestoneModel> _mechanicalEngineerRoadmap = [
    const MilestoneModel(id: '1', title: 'Calculus & Physics', description: 'Foundational science.', status: 'completed', progress: 1.0, requiredSkills: ['Math', 'Mechanics']),
    const MilestoneModel(id: '2', title: 'Thermodynamics', description: 'Energy and heat systems.', status: 'in-progress', progress: 0.3, requiredSkills: ['Entropy', 'Heat Transfer']),
    const MilestoneModel(id: '3', title: 'Fluid Mechanics', description: 'Fluid behavior dynamics.', status: 'locked', progress: 0.0, requiredSkills: ['Viscosity', 'Pressure']),
    const MilestoneModel(id: '4', title: 'CAD Design', description: 'Computer-aided design.', status: 'locked', progress: 0.0, requiredSkills: ['AutoCAD', 'SolidWorks']),
  ];

  final List<MilestoneModel> _creativeRoadmap = [
    const MilestoneModel(id: '1', title: 'Design Principles', description: 'Color and composition.', status: 'completed', progress: 1.0, requiredSkills: ['Color Theory', 'Typography']),
    const MilestoneModel(id: '2', title: 'Tools Mastery', description: 'Industry standard software.', status: 'in-progress', progress: 0.6, requiredSkills: ['Photoshop', 'Figma', 'Illustrator']),
    const MilestoneModel(id: '3', title: 'Portfolio', description: 'Showcase your work.', status: 'locked', progress: 0.0, requiredSkills: ['Behance', 'Personal Branding']),
  ];

  final List<MilestoneModel> _medicalRoadmap = [
    const MilestoneModel(id: '1', title: 'Pre-Med', description: 'Core basic sciences.', status: 'completed', progress: 1.0, requiredSkills: ['Biology', 'Organic Chem']),
    const MilestoneModel(id: '2', title: 'NEET/MCAT', description: 'Entrance preparation.', status: 'in-progress', progress: 0.8, requiredSkills: ['Problem Solving', 'Test Tactics']),
    const MilestoneModel(id: '3', title: 'Med School', description: 'Academic clinical study.', status: 'locked', progress: 0.0, requiredSkills: ['Anatomy', 'Pathology']),
    const MilestoneModel(id: '4', title: 'Residency', description: 'Hospital specialty training.', status: 'locked', progress: 0.0, requiredSkills: ['Clinical Skills', 'Ethics']),
  ];

    final List<MilestoneModel> _generalRoadmap = [
    const MilestoneModel(id: '1', title: 'Self Discovery', description: 'Aptitude tests.', status: 'completed', progress: 1.0, requiredSkills: ['Self Reflection']),
    const MilestoneModel(id: '2', title: 'Research', description: 'Career exploration.', status: 'in-progress', progress: 0.5, requiredSkills: ['Critical Thinking', 'Networking']),
    const MilestoneModel(id: '3', title: 'Skill Building', description: 'Upskilling phase.', status: 'locked', progress: 0.0, requiredSkills: ['Time Mgmt', 'Communication']),
  ];
}
