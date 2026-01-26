import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/user_model.dart';
import '../../models/experience_model.dart';
import '../../models/project_model.dart';
import '../../models/education_model.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../services/verification_service.dart';
import '../../widgets/proof_certificate_widget.dart';
import 'package:url_launcher/url_launcher.dart';

class CompanyView extends StatefulWidget {
  final UserModel user;
  final List<ExperienceModel> experiences;
  final List<ProjectModel> projects;
  final List<EducationModel> educations;
  final bool isDarkMode;
  final String roleTitle;
  final String roleDescription;
  final VoidCallback onAddExperience;
  final VoidCallback onAddProject;
  final VoidCallback onAddEducation;

  const CompanyView({
    super.key,
    required this.user,
    required this.experiences,
    required this.projects,
    required this.educations,
    required this.isDarkMode,
    required this.roleTitle,
    required this.roleDescription,
    required this.onAddExperience,
    required this.onAddProject,
    required this.onAddEducation,
  });

  @override
  State<CompanyView> createState() => _CompanyViewState();
}

class _CompanyViewState extends State<CompanyView> {
  bool _showAllExperience = false;

  Future<void> _showProof(String itemId) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => const Center(child: CircularProgressIndicator()),
      );

      final record = await VerificationService().getVerificationProof(itemId);

      if (mounted) {
        Navigator.pop(context); // Close loading
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (c) => ProofCertificateWidget(record: record),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load proof: $e')),
        );
      }
    }
  }

  void _showDetailPopup(BuildContext context, dynamic item, String type) {
    bool isVerified = false;
    String? itemId;
    if (item is ExperienceModel) {
      isVerified = item.verificationStatus == 'verified';
      itemId = item.id;
    } else if (item is ProjectModel) {
      isVerified = item.verificationStatus == 'verified';
      itemId = item.id;
    } else if (item is EducationModel) {
      isVerified = item.verificationStatus == 'verified';
      itemId = item.id;
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF0A0F1C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Image
                  SizedBox(
                    height: 200,
                    child: ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(20)),
                      child: _buildDetailImage(item),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          _getItemTitle(item),
                          style: GoogleFonts.merriweather(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Date Range
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                                size: 16, color: Colors.white54),
                            const SizedBox(width: 8),
                            Text(
                              _getItemDateRange(item),
                              style: GoogleFonts.spaceMono(
                                fontSize: 13,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Overview
                        if (_getItemDescription(item).isNotEmpty) ...[
                          Text(
                            "Overview",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _getItemDescription(item),
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              height: 1.6,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],

                        // Key Skills
                        if (_getItemSkills(item).isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            "Key Skills",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _getItemSkills(item).map((skill) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  skill,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: const Color(0xFFDFFF00),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],

                        // Visit Live Project Button
                        if (_getItemUrl(item) != null &&
                            _getItemUrl(item)!.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: TextButton.icon(
                              onPressed: () {
                                _launchUrl(_getItemUrl(item)!);
                              },
                              icon: const Icon(Icons.arrow_outward_rounded,
                                  size: 16, color: Colors.black),
                              label: Text(
                                "Visit Live Project",
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFFDFFF00), // Lime
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],

                        if (isVerified && itemId != null) ...[
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => _showProof(itemId!),
                              icon: const Icon(Icons.verified_user_rounded,
                                  size: 18, color: Color(0xFF00FF94)),
                              label: Text("View Verification Proof",
                                  style: GoogleFonts.inter(
                                      color: const Color(0xFF00FF94))),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                side:
                                    const BorderSide(color: Color(0xFF00FF94)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailImage(dynamic item) {
    String? imageUrl;
    if (item is ProjectModel) {
      imageUrl = item.image ?? (item.media.isNotEmpty ? item.media[0] : null);
    } else if (item is ExperienceModel) {
      imageUrl = item.media.isNotEmpty ? item.media[0] : item.logo;
    } else if (item is EducationModel) {
      imageUrl = item.media.isNotEmpty ? item.media[0] : item.logo;
    }

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: Colors.white.withOpacity(0.05),
          child: const Icon(Icons.image_not_supported, color: Colors.white24),
        ),
      );
    }
    return Container(
      color: Colors.white.withOpacity(0.05),
      child: const Icon(Icons.image, size: 48, color: Colors.white24),
    );
  }

  String _getItemTitle(dynamic item) {
    if (item is ProjectModel) return item.title;
    if (item is ExperienceModel) return item.title;
    if (item is EducationModel) return item.degree ?? 'Degree';
    return '';
  }

  String _getItemDateRange(dynamic item) {
    if (item is ProjectModel) {
      return "${item.startYear} - ${item.currentlyWorking ? 'Present' : item.endYear}";
    }
    if (item is ExperienceModel) {
      return "${item.startYear} - ${item.currentlyWorking ? 'Present' : item.endYear}";
    }
    if (item is EducationModel) {
      return "${item.startYear} - ${item.endYear ?? 'N/A'}";
    }
    return '';
  }

  String _getItemDescription(dynamic item) {
    if (item is ProjectModel) return item.description ?? '';
    if (item is ExperienceModel) return item.description ?? '';
    return '';
  }

  List<String> _getItemSkills(dynamic item) {
    if (item is ProjectModel) return item.skills;
    if (item is ExperienceModel) return item.skills;
    return [];
  }

  String? _getItemUrl(dynamic item) {
    if (item is ProjectModel) return item.url;
    return null;
  }

  Future<void> _launchUrl(String urlString) async {
    if (urlString.isEmpty) return;
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $urlString')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAuthorityHeader(),
        _buildSectionDivider(),
        _buildIntegrations(widget.user),
        if (widget.experiences.isNotEmpty) ...[
          _buildSectionTitle(Icons.work_outline_rounded, "Work Experience"),
          _buildProfessionalExperience(widget.experiences),
        ],
        if (widget.projects.isNotEmpty) ...[
          _buildSectionTitle(Icons.rocket_launch_rounded, "Key Projects"),
          _buildProfessionalProjects(widget.projects),
        ],
        if (widget.educations.isNotEmpty) ...[
          _buildSectionTitle(Icons.school_outlined, "Education"),
          _buildProfessionalEducation(widget.educations),
        ],
      ],
    );
  }

  Widget _buildAuthorityHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: Colors.white.withOpacity(0.1),
                  width: 1), // Subtle border
            ),
            child: CircleAvatar(
              radius: 32,
              backgroundColor: const Color(0xFF0A0F1C),
              backgroundImage: (widget.user.avatarUrl != null &&
                      widget.user.avatarUrl!.isNotEmpty)
                  ? NetworkImage(widget.user.avatarUrl!)
                  : null,
              child: (widget.user.avatarUrl == null ||
                      widget.user.avatarUrl!.isEmpty)
                  ? Text(
                      widget.user.name.isNotEmpty
                          ? widget.user.name[0].toUpperCase()
                          : '?',
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      widget.user.name,
                      style: GoogleFonts.inter(
                        // Clean sans-serif
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  widget.roleTitle.isNotEmpty
                      ? widget.roleTitle
                      : "Digital Creator",
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
                if (widget.roleDescription.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      widget.roleDescription,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        height: 1.5,
                        color: Colors.white54,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntegrations(UserModel user) {
    if (user.socialLinks == null) return const SizedBox.shrink();
    final links = user.socialLinks!;
    final hasLinks = (links.github?.isNotEmpty ?? false) ||
        (links.linkedin?.isNotEmpty ?? false) ||
        (links.twitter?.isNotEmpty ?? false) ||
        (links.website?.isNotEmpty ?? false) ||
        (links.dribbble?.isNotEmpty ?? false) ||
        (links.leetcode?.isNotEmpty ?? false) ||
        (links.codeforces?.isNotEmpty ?? false) ||
        (links.hackerrank?.isNotEmpty ?? false) ||
        (user.customLinks != null && user.customLinks!.isNotEmpty);

    if (!hasLinks) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "INTEGRATIONS",
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: Colors.white38,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              ...[
                'github',
                'linkedin',
                'twitter',
                'website',
                'dribbble',
                'leetcode',
                'codeforces',
                'hackerrank'
              ].map((platform) {
                final url = links.getFullUrl(platform);
                final display = links.getDisplayHandle(platform);
                if (url == null || display == null)
                  return const SizedBox.shrink();

                IconData icon;
                switch (platform) {
                  case 'github':
                    icon = FontAwesomeIcons.github;
                    break;
                  case 'linkedin':
                    icon = FontAwesomeIcons.linkedinIn;
                    break;
                  case 'twitter':
                    icon = FontAwesomeIcons.xTwitter;
                    break;
                  case 'website':
                    icon = Icons.language;
                    break;
                  case 'dribbble':
                    icon = FontAwesomeIcons.dribbble;
                    break;
                  case 'leetcode':
                    icon = Icons.terminal_rounded;
                    break;
                  case 'codeforces':
                    icon = Icons.bar_chart_rounded;
                    break;
                  case 'hackerrank':
                    icon = FontAwesomeIcons.hackerrank;
                    break;
                  default:
                    icon = Icons.link_rounded;
                }

                return _buildMinimalIntegrationItem(icon, url, display);
              }),
              if (user.customLinks != null)
                ...user.customLinks!.map((cl) {
                  String url = cl.url;
                  // Simplified display for custom link
                  String display = url;
                  if (display.endsWith('/'))
                    display = display.substring(0, display.length - 1);
                  display = display.split('/').last;

                  return _buildMinimalIntegrationItem(
                      Icons.link_rounded, url, display);
                }),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMinimalIntegrationItem(
      IconData icon, String url, String display) {
    return InkWell(
      onTap: () => _launchUrl(url),
      borderRadius: BorderRadius.circular(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Icon(icon, size: 22, color: Colors.white),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 60,
            child: Text(
              display,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 18), // Subtle icons
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      child: Divider(color: Colors.white.withOpacity(0.05), height: 1),
    );
  }

  Widget _buildProfessionalExperience(List<ExperienceModel> experiences) {
    final displayExperiences =
        _showAllExperience ? experiences : experiences.take(3).toList();

    return Column(
      children: [
        ...displayExperiences.map((exp) => _buildStyledProfessionalItem(
              context,
              exp.title,
              exp.company,
              exp.startYear ?? "",
              exp.endYear ?? "",
              exp.description ?? "",
              imageUrl: exp.media.isNotEmpty ? exp.media[0] : exp.logo,
              isVerifiedStatus: exp.verificationStatus == 'verified',
              onVerifyTap: () => _showProof(exp.id),
              onTap: () => _showDetailPopup(context, exp, 'Experience'),
            )),
        if (experiences.length > 3)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: GestureDetector(
              onTap: () =>
                  setState(() => _showAllExperience = !_showAllExperience),
              child: Text(
                _showAllExperience ? "Show Less" : "Show All",
                style: GoogleFonts.inter(
                    color: Colors.white38, fontWeight: FontWeight.w600),
              ),
            ),
          ),
      ],
    );
  }

  // Custom styled item for the "Cool and Calm" look - Minimal Card
  Widget _buildStyledProfessionalItem(
    BuildContext context,
    String title,
    String subtitle,
    String start,
    String end,
    String description, {
    String? imageUrl,
    bool isVerifiedStatus = false,
    VoidCallback? onVerifyTap,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.transparent, // Transparent background for calm look
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: Colors.white.withOpacity(0.05)), // Very subtle border
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05), // Subtle placeholder
                    shape: BoxShape.circle, // Circular shape for softer feel
                  ),
                  child: ClipOval(
                    child: imageUrl != null && imageUrl.isNotEmpty
                        ? Image.network(imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(Icons.business,
                                color: Colors.white38, size: 20))
                        : Icon(Icons.business, color: Colors.white38, size: 20),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      end.isEmpty || end == "Present"
                          ? "Present"
                          : "$start - $end",
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: Colors.white38,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isVerifiedStatus)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: InkWell(
                          onTap: onVerifyTap,
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color:
                                      const Color(0xFFFFF59D).withOpacity(0.5)),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified_user_outlined,
                                    size: 10, color: const Color(0xFFFFF59D)),
                                const SizedBox(width: 4),
                                Text(
                                  "Proof",
                                  style: GoogleFonts.inter(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFFFF59D),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            if (description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(
                    top: 12, left: 58), // Indent to align with text start
                child: Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    height: 1.5,
                    color: Colors.white54,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfessionalProjects(List<ProjectModel> projects) {
    if (projects.isEmpty) return const SizedBox.shrink();
    return Column(
      children: projects
          .take(3)
          .map((proj) => _buildStyledProfessionalItem(
                context,
                proj.title,
                "Project",
                proj.startYear ?? "",
                proj.endYear ?? "",
                proj.description ?? "",
                imageUrl: proj.media.isNotEmpty ? proj.media[0] : proj.image,
                isVerifiedStatus: proj.verificationStatus == 'verified',
                onVerifyTap: () => _showProof(proj.id),
                onTap: () => _showDetailPopup(context, proj, 'Project'),
              ))
          .toList(),
    );
  }

  Widget _buildProfessionalEducation(List<EducationModel> educations) {
    if (educations.isEmpty) return const SizedBox.shrink();
    return Column(
      children: educations
          .map((edu) => _buildStyledProfessionalItem(
                context,
                edu.degree ?? "Degree",
                edu.school,
                edu.startYear ?? "",
                edu.endYear ?? "",
                "", // Description often empty for education
                imageUrl: edu.media.isNotEmpty ? edu.media[0] : edu.logo,
                isVerifiedStatus: edu.verificationStatus == 'verified',
                onVerifyTap: () => _showProof(edu.id),
                onTap: () => _showDetailPopup(context, edu, 'Education'),
              ))
          .toList(),
    );
  }
}
