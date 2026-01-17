import '../models/post_model.dart';
import '../models/skill_cert_publica_model.dart';
import '../models/user_model.dart';
import '../models/portfolio_model.dart';
import '../models/education_model.dart';
import '../models/experience_model.dart';
import '../models/project_model.dart';
import '../models/integration_model.dart';

class DummyData {
  static final UserModel currentUser = UserModel(
    id: 'u123',
    email: 'alex.rivera@example.com',
    passwordHash: 'hashed_password',
    username: 'alex_rivera',
    fullName: 'Alex Rivera',
    avatarUrl: 'https://ui-avatars.com/api/?name=Alex+Rivera&background=00D9A5&color=fff',
    publicPortfolioId: 'p2',
    createdAt: DateTime(2024, 1, 15),
    title: 'Senior Product Designer',
    bio: 'Passionate about creating intuitive user experiences and building meaningful digital products. 5+ years of experience in UI/UX design.',
    portfolioUrl: 'alexrivera.design',
  );

  final dummyPosts = [
    PostModel(id: '1', imageUrl: 'https://picsum.photos/400/400?random=1', caption: 'Design showcase', likes: 234),
    PostModel(id: '2', imageUrl: 'https://picsum.photos/400/400?random=2', caption: 'UI work', likes: 189),
    PostModel(id: '3', imageUrl: 'https://picsum.photos/400/400?random=3', caption: 'New project', likes: 456),
    PostModel(id: '4', imageUrl: 'https://picsum.photos/400/400?random=4', caption: 'Case study', likes: 321),
    PostModel(id: '5', imageUrl: 'https://picsum.photos/400/400?random=5', caption: 'Portfolio piece', likes: 278),
    PostModel(id: '6', imageUrl: 'https://picsum.photos/400/400?random=6', caption: 'Branding work', likes: 412),
    PostModel(id: '7', imageUrl: 'https://picsum.photos/400/400?random=7', caption: 'Case study', likes: 321),
    PostModel(id: '8', imageUrl: 'https://picsum.photos/400/400?random=8', caption: 'Portfolio piece', likes: 278),
    PostModel(id: '9', imageUrl: 'https://picsum.photos/400/400?random=9', caption: 'Branding work', likes: 412),
  ];

  /// SKILLS
  static List<SkillModel> skills = [
    SkillModel(name: 'Flutter'),
    SkillModel(name: 'Dart'),
    SkillModel(name: 'Firebase'),
    SkillModel(name: 'REST API'),
  ];

  /// CERTIFICATIONS
  static List<CertificationModel> certifications = [
    CertificationModel(
      title: 'Flutter Developer',
      issuer: 'Google',
    ),
    CertificationModel(
      title: 'Firebase Basics',
      issuer: 'Udemy',
    ),
  ];

  /// PUBLICATIONS
  static List<PublicationModel> publications = [
    PublicationModel(
      title: 'Mobile App Architecture',
      description: 'Best practices for scalable apps',
    ),
    PublicationModel(
      title: 'State Management in Flutter',
      description: 'Riverpod vs Bloc',
    ),
  ];

  static final List<PortfolioModel> portfolios = [
    PortfolioModel(
      id: 'p1',
      userId: 'u123',
      name: 'Product Designer',
      description: 'Frontend Developer',
      isDefault: true,
      educationIds: ['e1', 'e2'],
      experienceIds: ['exp1', 'exp2'],
      projectIds: ['proj1', 'proj2'],
      itemsCount: 8,
      createdAt: DateTime(2026, 1, 13, 10, 10),
      updatedAt: DateTime(2026, 1, 13, 10, 10),
    ),
    PortfolioModel(
      id: 'p2',
      userId: 'u123',
      name: 'Frontend Dev',
      description: 'Senior Designer • NYC',
      isDefault: false,
      educationIds: [],
      experienceIds: [],
      projectIds: [],
      itemsCount: 5,
      createdAt: DateTime(2026, 1, 13, 10, 10),
      updatedAt: DateTime(2026, 1, 13, 10, 10),
    ),
  ];

  static final List<EducationModel> educations = [
    EducationModel(
      id: 'e1',
      userId: 'u123',
      school: 'Rhode Island School of Design',
      degree: 'BFA Communication Design',
      fieldOfStudy: 'Communication Design',
      grade: '3.8/4.0',
      startMonth: 9,
      startYear: 2016,
      endMonth: 5,
      endYear: 2020,
      description: 'Focus on digital design and user experience',
      skills: ['UI Design', 'Typography', 'Adobe Creative Suite'],
      createdAt: DateTime(2026, 1, 13, 10, 5),
      updatedAt: DateTime(2026, 1, 13, 10, 5),
    ),
    EducationModel(
      id: 'e2',
      userId: 'u456',
      school: 'Mumbai University',
      degree: 'Bachelor of Science',
      fieldOfStudy: 'Information Technology',
      grade: '9.4/10',
      startMonth: 6,
      startYear: 2022,
      endMonth: 4,
      endYear: 2025,
      description: 'Focus on Coding',
      skills: ['Flutter', 'React-Native', 'Node.js'],
      createdAt: DateTime(2026, 1, 13, 10, 5),
      updatedAt: DateTime(2026, 1, 13, 10, 5),
    ),
  ];

  static final List<ExperienceModel> experiences = [
    ExperienceModel(
      id: 'exp1',
      userId: 'u123',
      title: 'Senior Product Designer',
      employmentType: EmploymentType.fullTime,
      company: 'Stripe',
      location: 'San Francisco, CA',
      locationType: LocationType.hybrid,
      isCurrentRole: true,
      startMonth: 1,
      startYear: 2021,
      description: 'Leading design for financial infrastructure and checkout experiences for global markets.',
      skills: ['Figma', 'Design Systems', 'User Research'],
      createdAt: DateTime(2026, 1, 13, 10, 6),
      updatedAt: DateTime(2026, 1, 13, 10, 6),
    ),
    ExperienceModel(
      id: 'exp2',
      userId: 'u123',
      title: 'Lead UI Designer',
      employmentType: EmploymentType.fullTime,
      company: 'Robinhood',
      location: 'Remote',
      locationType: LocationType.remote,
      isCurrentRole: false,
      startMonth: 3,
      startYear: 2018,
      endMonth: 12,
      endYear: 2021,
      description: 'Redesigned core trading experiences and established new design patterns for mobile.',
      skills: ['Mobile Design', 'Prototyping', 'A/B Testing'],
      createdAt: DateTime(2026, 1, 13, 10, 7),
      updatedAt: DateTime(2026, 1, 13, 10, 7),
    ),
  ];

  static final List<ProjectModel> projects = [
    ProjectModel(
      id: 'proj1',
      userId: 'u123',
      name: 'Open Source UI Kit',
      description: 'Modern design system for high-performance applications built on Tailwind CSS',
      projectUrl: 'https://github.com/alex/ui-kit',
      techStack: ['React', 'Tailwind CSS', 'TypeScript'],
      isCurrentlyWorking: false,
      startMonth: 1,
      startYear: 2023,
      endMonth: 6,
      endYear: 2023,
      skills: ['Component Design', 'Documentation', 'Open Source'],
      portfolioHighlight: true,
      createdAt: DateTime(2026, 1, 13, 10, 8),
      updatedAt: DateTime(2026, 1, 13, 10, 8),
    ),
    ProjectModel(
      id: 'proj2',
      userId: 'u123',
      name: 'Crypto Dashboard',
      description: 'Real-time market data visualization for high-stakes crypto portfolio management',
      projectUrl: 'https://crypto-dash.example.com',
      techStack: ['Vue.js', 'D3.js', 'WebSocket'],
      isCurrentlyWorking: true,
      startMonth: 9,
      startYear: 2023,
      skills: ['Data Visualization', 'Real-time Systems'],
      portfolioHighlight: false,
      createdAt: DateTime(2026, 1, 13, 10, 9),
      updatedAt: DateTime(2026, 1, 13, 10, 9),
    ),
  ];

  static final List<IntegrationModel> integrations = [
    IntegrationModel(
      id: 'int1',
      name: 'GitHub',
      description: 'Heatmaps, Top Languages',
      icon: 'github',
      status: IntegrationStatus.connected,
      lastSynced: DateTime.now().subtract(const Duration(hours: 2)),
      syncData: {'repositories': 24, 'contributions': 1247},
    ),
    IntegrationModel(
      id: 'int2',
      name: 'LeetCode',
      description: 'Problem Solving Stats, Rank',
      icon: 'leetcode',
      status: IntegrationStatus.disconnected,
    ),
    IntegrationModel(
      id: 'int3',
      name: 'Codeforces',
      description: 'Rating, Contest Participation',
      icon: 'codeforces',
      status: IntegrationStatus.disconnected,
    ),
    IntegrationModel(
      id: 'int4',
      name: 'HackerRank',
      description: 'Certifications, Skills Verified',
      icon: 'hackerrank',
      status: IntegrationStatus.disconnected,
    ),
  ];
}