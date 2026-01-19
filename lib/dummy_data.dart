// ==================== FILE: lib/data/organization_dummy_data.dart ====================

class AlumniMember {
  final String id;
  final String name;
  final String title;
  final String? avatarUrl;

  AlumniMember({
    required this.id,
    required this.name,
    required this.title,
    this.avatarUrl,
  });
}

class ActiveMember {
  final String id;
  final String name;
  final String title;
  final String department;
  final String? avatarUrl;

  ActiveMember({
    required this.id,
    required this.name,
    required this.title,
    required this.department,
    this.avatarUrl,
  });
}

class ActiveProject {
  final String id;
  final String title;
  final String description;
  final String status;
  final String? imageUrl;
  final List<String> contributorAvatars;
  final int additionalContributors;

  ActiveProject({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    this.imageUrl,
    required this.contributorAvatars,
    this.additionalContributors = 0,
  });
}

class OrgPost {
  final String id;
  final String content;
  final String? imageUrl;
  final String timeAgo;
  final String likes;
  final String comments;

  OrgPost({
    required this.id,
    required this.content,
    this.imageUrl,
    required this.timeAgo,
    required this.likes,
    required this.comments,
  });
}

class OrganizationDummyData {
  static final organization = {
    'id': 'org_001',
    'name': 'Stanford University',
    'tagline': 'Global Research & Innovation Hub',
    'description':
        'Dedicated to pioneering research and transformative education since 1885. Fostering a community of global leaders and innovators in Silicon Valley and beyond.',
    'logo':
        'https://upload.wikimedia.org/wikipedia/commons/thumb/b/b5/Seal_of_Leland_Stanford_Junior_University.svg/1200px-Seal_of_Leland_Stanford_Junior_University.svg.png',
    'isVerified': true,
    'followerCount': 1250000,
  };

  static final featuredAlumni = [
    AlumniMember(
      id: 'alumni_1',
      name: 'Sarah Chen',
      title: 'CEO, TechFlow',
      avatarUrl: 'https://i.pravatar.cc/150?img=1',
    ),
    AlumniMember(
      id: 'alumni_2',
      name: 'Marcus Vane',
      title: 'Lead Researcher',
      avatarUrl: 'https://i.pravatar.cc/150?img=2',
    ),
    AlumniMember(
      id: 'alumni_3',
      name: 'Elena Rossi',
      title: 'VP Eng, Apex',
      avatarUrl: 'https://i.pravatar.cc/150?img=3',
    ),
    AlumniMember(
      id: 'alumni_4',
      name: 'David Park',
      title: 'Senior Scientist',
      avatarUrl: 'https://i.pravatar.cc/150?img=4',
    ),
  ];

  static final activeMembers = [
    ActiveMember(
      id: 'member_1',
      name: 'Julianne Moore',
      title: 'Postdoctoral Researcher',
      department: 'AI Ethics',
      avatarUrl: 'https://i.pravatar.cc/150?img=5',
    ),
    ActiveMember(
      id: 'member_2',
      name: 'Kevin Sterling',
      title: 'Master of Engineering',
      department: 'Robotics',
      avatarUrl: 'https://i.pravatar.cc/150?img=6',
    ),
    ActiveMember(
      id: 'member_3',
      name: 'Priya Sharma',
      title: 'PhD Candidate',
      department: 'Quantum Computing',
      avatarUrl: 'https://i.pravatar.cc/150?img=7',
    ),
  ];

  static final activeProjects = [
    ActiveProject(
      id: 'project_1',
      title: 'Mars Habitation Architecture',
      description:
          'Next-gen structural integrity research for planetary colonization.',
      status: 'Active',
      imageUrl:
          'https://images.unsplash.com/photo-1532094349884-543bc11b234d?w=800',
      contributorAvatars: [
        'https://i.pravatar.cc/150?img=8',
        'https://i.pravatar.cc/150?img=9',
      ],
      additionalContributors: 14,
    ),
    ActiveProject(
      id: 'project_2',
      title: 'Sustainable Energy Grid',
      description:
          'Innovative solar and wind integration systems for urban infrastructure.',
      status: 'Active',
      imageUrl:
          'https://images.unsplash.com/photo-1509391366360-2e959784a276?w=800',
      contributorAvatars: [
        'https://i.pravatar.cc/150?img=10',
        'https://i.pravatar.cc/150?img=11',
      ],
      additionalContributors: 8,
    ),
  ];

  static final posts = [
    OrgPost(
      id: 'post_1',
      content:
          'Excited to announce our latest research on sustainable energy systems has been published in Nature. This breakthrough could reduce carbon storage costs by up to 40%. 🌍⚡ #Sustainability #Research #Innovation',
      imageUrl:
          'https://images.unsplash.com/photo-1473341304170-971dccb5ac1e?w=800',
      timeAgo: '2 hours ago',
      likes: '1.2k',
      comments: '48',
    ),
    OrgPost(
      id: 'post_2',
      content:
          'Join us tomorrow for the Annual AI & Ethics Symposium. We\'re hosting industry leaders to discuss the future of responsible machine learning.',
      imageUrl:
          'https://images.unsplash.com/photo-1677442136019-21780ecad995?w=800',
      timeAgo: '5 hours ago',
      likes: '850',
      comments: '12',
    ),
    OrgPost(
      id: 'post_3',
      content:
          'Our architecture students presented their final designs for the new campus community hub. The focus on biophilic design and inclusive spaces is truly inspiring. 🌿',
      imageUrl:
          'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=800',
      timeAgo: 'Yesterday',
      likes: '2.4k',
      comments: '114',
    ),
  ];
}
