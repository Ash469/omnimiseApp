import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../models/achievement_model.dart';
import '../../models/certification_model.dart';
import '../../models/skill_cert_publica_model.dart';
import '../../utils/colors.dart';
import '../../models/education_model.dart';
import '../../models/experience_model.dart';
import '../../models/project_model.dart';
import '../../models/connection_story_model.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../models/achievement_model.dart';

class HighlightStoryBuilder {
  final IconData categoryIcon;
  // getMonthName is no longer needed for these models as they store dates as Strings
  // final String Function(int) getMonthName;

  HighlightStoryBuilder({
    required this.categoryIcon,
    // required this.getMonthName,
  });

  /// ENTRY POINT (used by screen)
  Widget build(dynamic item) {
    if (item is EducationModel) return _buildEducationStory(item);
    if (item is ExperienceModel) return _buildExperienceStory(item);
    if (item is ProjectModel) return _buildProjectStory(item);
    if (item is SkillModel) return _buildSkillStory(item);
    if (item is PublicationModel) return _buildPublicationStory(item);
    if (item is ConnectionStoryModel) return _buildConnectionStory(item);
    if (item is AchievementModel) return _buildAchievementStory(item);
    if (item is CertificationModel) return _buildCertificationStory(item);
    return const SizedBox();
  }

  Widget _buildEducationStory(EducationModel edu) {
    final duration =
        '${edu.startMonth ?? ''} ${edu.startYear ?? ''} - ${edu.endMonth != null ? '${edu.endMonth ?? ''} ${edu.endYear ?? ''}' : 'Present'}';
    final hasMedia = edu.media.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: hasMedia
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: edu.media.first, // media is List<String>
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Icon(
                    categoryIcon,
                    size: 90,
                    color: AppColors.primary,
                  ),
                  placeholder: (_, __) =>
                      Container(color: Colors.white10),
                ),
              )
                  : Icon(
                categoryIcon,
                size: 90,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              edu.school,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              edu.degree ?? '',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            if (edu.fieldOfStudy != null) ...[
              const SizedBox(height: 8),
              Text(
                edu.fieldOfStudy!,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              duration,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.white60,
              ),
            ),
            if (edu.grade != null) ...[
              const SizedBox(height: 8),
              Text(
                'GPA: ${edu.grade}',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.Green,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSkillStory(SkillModel skill) {
    final hasMedia = skill.mediaUrls != null && skill.mediaUrls!.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: hasMedia
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: skill.mediaUrls!,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Icon(
                    categoryIcon,
                    size: 90,
                    color: AppColors.primary,
                  ),
                  placeholder: (_, __) =>
                      Container(color: Colors.white10),
                ),
              )
                  : Icon(
                categoryIcon,
                size: 90,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              skill.name,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
  //
  // Widget _buildCertStory(CertificationModel cert) {
  //   // final date = cert.issueDate ??
  //   //     (ach.issueYear != null
  //   //         ? '${ach.issueMonth ?? ''} ${ach.issueYear}'
  //   //         : '');
  //   final hasMedia = cert.media.isNotEmpty;
  //
  //   return Center(
  //     child: Padding(
  //       padding: const EdgeInsets.symmetric(horizontal: 24),
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           Container(
  //             width: 200,
  //             height: 200,
  //             decoration: BoxDecoration(
  //               color: Colors.white.withOpacity(0.15),
  //               borderRadius: BorderRadius.circular(20),
  //               border: Border.all(
  //                 color: Colors.white.withOpacity(0.2),
  //                 width: 1.5,
  //               ),
  //               boxShadow: [
  //                 BoxShadow(
  //                   color: Colors.black.withOpacity(0.2),
  //                   blurRadius: 20,
  //                   offset: const Offset(0, 10),
  //                 ),
  //               ],
  //             ),
  //             child: hasMedia
  //                 ? ClipRRect(
  //               borderRadius: BorderRadius.circular(20),
  //               child: CachedNetworkImage(
  //                 imageUrl: cert.media.first,
  //                 fit: BoxFit.cover,
  //                 errorWidget: (_, __, ___) => Icon(
  //                   categoryIcon,
  //                   size: 90,
  //                   color: AppColors.primary,
  //                 ),
  //                 placeholder: (_, __) =>
  //                     Container(color: Colors.white10),
  //               ),
  //             )
  //                 : Icon(
  //               categoryIcon,
  //               size: 90,
  //               color: AppColors.primary,
  //             ),
  //           ),
  //           const SizedBox(height: 32),
  //           Text(
  //             cert.title,
  //             textAlign: TextAlign.center,
  //             style: GoogleFonts.inter(
  //               fontSize: 28,
  //               fontWeight: FontWeight.w700,
  //               color: Colors.white,
  //             ),
  //           ),
  //           const SizedBox(height: 32),
  //           Text(
  //             cert.issuer,
  //             textAlign: TextAlign.center,
  //             style: GoogleFonts.inter(
  //               fontSize: 28,
  //               fontWeight: FontWeight.w700,
  //               color: Colors.white,
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildPublicationStory(PublicationModel pub) {
    final hasMedia = pub.mediaUrls != null && pub.mediaUrls!.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: hasMedia
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: pub.mediaUrls!,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Icon(
                    categoryIcon,
                    size: 90,
                    color: AppColors.primary,
                  ),
                  placeholder: (_, __) =>
                      Container(color: Colors.white10),
                ),
              )
                  : Icon(
                categoryIcon,
                size: 90,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              pub.title,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              pub.description,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExperienceStory(ExperienceModel exp) {
    final duration =
        '${exp.startMonth ?? ''} ${exp.startYear ?? ''} - ${exp.currentlyWorking ? 'Present' : '${exp.endMonth ?? ''} ${exp.endYear ?? ''}'}';
    final hasMedia = exp.media.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: hasMedia
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: exp.media.first,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Icon(
                    categoryIcon,
                    size: 90,
                    color: AppColors.primary,
                  ),
                  placeholder: (_, __) =>
                      Container(color: Colors.white10),
                ),
              )
                  : Icon(
                categoryIcon,
                size: 90,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              exp.company,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              exp.title,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              duration,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.white60,
              ),
            ),
            if (exp.location != null) ...[
              const SizedBox(height: 8),
              Text(
                exp.location!,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProjectStory(ProjectModel project) {
    print('Projects count: ${project}');
    final duration = project.startYear != null
        ? '${project.startMonth ?? ''} ${project.startYear!} '
        '- ${project.currentlyWorking ? 'Present' : '${project.endMonth ?? ''} ${project.endYear ?? ''}'}'
        : 'Ongoing';

    final hasMedia = project.media.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: hasMedia
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: project.media.first,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Icon(
                    categoryIcon,
                    size: 90,
                    color: AppColors.primary,
                  ),
                  placeholder: (_, __) =>
                      Container(color: Colors.white10),
                ),
              )
                  : Icon(
                categoryIcon,
                size: 90,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              project.title,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            if (project.description != null) ...[
              const SizedBox(height: 12),
              Text(
                project.description!,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              duration,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.white60,
              ),
            ),
            if (project.url != null && project.url!.isNotEmpty) ...[
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () async {
                  final uri = Uri.parse(project.url!);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.link, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'View Project',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionStory(ConnectionStoryModel connection) {
    IconData icon;
    Color color;
    switch (connection.platform.toLowerCase()) {
      case 'github':
        icon = FontAwesomeIcons.github;
        color = Colors.white;
        break;
      case 'linkedin':
        icon = FontAwesomeIcons.linkedin;
        color = const Color(0xFF0077B5);
        break;
      case 'behance':
        icon = FontAwesomeIcons.behance;
        color = const Color(0xFF1769FF);
        break;
      case 'instagram':
        icon = FontAwesomeIcons.instagram;
        color = const Color(0xFFEA4C89);
        break;
      case 'resume':
        icon = Icons.description_rounded;
        color = const Color(0xFFDFFF00);
        break;
      case 'dribbble':
        icon = FontAwesomeIcons.dribbble;
        color = const Color(0xFFEA4C89);
        break;
      case 'leetcode':
        icon = Icons.terminal_rounded;
        color = const Color(0xFFFFA116);
        break;
      case 'codeforces':
        icon = Icons.bar_chart_rounded;
        color = const Color(0xFF1F8ACB);
        break;
      case 'hackerrank':
        icon = FontAwesomeIcons.hackerrank;
        color = const Color(0xFF00EA64);
        break;
      case 'facebook':
        icon = FontAwesomeIcons.facebook;
        color = const Color(0xFF1877F2);
        break;
      case 'twitter':
      case 'x':
        icon = FontAwesomeIcons.xTwitter;
        color = Colors.white;
        break;
      case 'website':
        icon = Icons.language;
        color = AppColors.primary;
        break;
      default:
        icon = Icons.link;
        color = Colors.white;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Center(
                child: FaIcon(
                  icon,
                  size: 70,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 48),
            Text(
              connection.platform,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              connection.url,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.white60,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 48),
            GestureDetector(
              onTap: () async {
                final uri = Uri.parse(connection.url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: color.withOpacity(0.5), width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(icon, color: color, size: 20),
                    const SizedBox(width: 12),
                    Text(
                      'Connect',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementStory(AchievementModel ach) {
    final date = ach.issueDate ??
        (ach.issueYear != null
            ? '${ach.issueMonth ?? ''} ${ach.issueYear}'
            : '');
    final hasMedia = ach.media.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: hasMedia
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: ach.media.first,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Icon(
                    categoryIcon,
                    size: 90,
                    color: AppColors.primary,
                  ),
                  placeholder: (_, __) =>
                      Container(color: Colors.white10),
                ),
              )
                  : Icon(
                categoryIcon,
                size: 90,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              ach.title,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              ach.issuer,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            if (date.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                date,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white60,
                ),
              ),
            ],
            if (ach.description != null && ach.description!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                ach.description!,
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
            ],
            if (ach.url != null && ach.url!.isNotEmpty) ...[
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () async {
                  final uri = Uri.parse(ach.url!);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.link, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'View Credential',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCertificationStory(CertificationModel cert) {
    final date = cert.issueYear != null
        ? '${cert.issueMonth ?? ''} ${cert.issueYear}'
        : '';
    final hasMedia = cert.media.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: hasMedia
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: cert.media.first,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Icon(
                    categoryIcon,
                    size: 90,
                    color: AppColors.primary,
                  ),
                  placeholder: (_, __) =>
                      Container(color: Colors.white10),
                ),
              )
                  : Icon(
                categoryIcon,
                size: 90,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              cert.title,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              cert.issuer,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            if (date.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                date,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white60,
                ),
              ),
            ],
            if (cert.description != null && cert.description!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                cert.description!,
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
            ],
            if (cert.url.isNotEmpty) ...[
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () async {
                  final uri = Uri.parse(cert.url!);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.link, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'View Credential',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}