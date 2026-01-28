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
import '../../widgets/qr_modal.dart';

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
  bool _showAllProjects = false;
  bool _showAllEducation = false;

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
                  Padding(
                    padding: const EdgeInsets.all(2),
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
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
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
              // QR Badge
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      barrierColor: Colors.black.withOpacity(0.8),
                      builder: (context) => QRModal(
                        profileLink:
                            'https://omnimise.com/portfolio/${widget.user.username}',
                        name: widget.user.name,
                        subtitle: '@${widget.user.username}',
                        avatarUrl: widget.user.avatarUrl,
                        isOrganization: false,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDFFF00),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF0A0F1C),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.qr_code_rounded,
                      size: 14,
                      color: Color(0xFF0A0F1C),
                    ),
                  ),
                ),
              ),
            ],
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
              ].where((platform) {
                final url = links.getFullUrl(platform);
                final display = links.getDisplayHandle(platform);
                return url != null && display != null;
              }).map((platform) {
                final url = links.getFullUrl(platform)!;
                final display = links.getDisplayHandle(platform)!;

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
                ...user.customLinks!.where((cl) => cl.url.isNotEmpty).map((cl) {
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
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      child: Divider(color: Colors.white.withOpacity(0.05), height: 1),
    );
  }

  Widget _buildProfessionalExperience(List<ExperienceModel> experiences) {
    const int initialLimit = 2;
    final displayExperiences = _showAllExperience
        ? experiences
        : experiences.take(initialLimit).toList();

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
        if (experiences.length > initialLimit)
          _buildToggleButton(
            _showAllExperience,
            () => setState(() => _showAllExperience = !_showAllExperience),
          ),
      ],
    );
  }

  Widget _buildToggleButton(bool isExpanded, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            isExpanded ? "Show Less" : "Show All",
            style: GoogleFonts.inter(
              color: Colors.white38,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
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
                            errorBuilder: (_, __, ___) => const Icon(
                                Icons.business,
                                color: Colors.white38,
                                size: 20))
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
                                const Icon(Icons.verified_user_outlined,
                                    size: 10, color: Color(0xFFFFF59D)),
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
    const int initialLimit = 4;
    final displayProjects =
        _showAllProjects ? projects : projects.take(initialLimit).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.0, // Square cards
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: displayProjects.length,
            itemBuilder: (context, index) {
              final proj = displayProjects[index];
              return _buildSquareProjectCard(proj);
            },
          ),
        ),
        if (projects.length > initialLimit)
          _buildToggleButton(
            _showAllProjects,
            () => setState(() => _showAllProjects = !_showAllProjects),
          ),
      ],
    );
  }

  Widget _buildSquareProjectCard(ProjectModel proj) {
    final String? imageUrl = proj.media.isNotEmpty ? proj.media[0] : proj.image;

    return InkWell(
      onTap: () => _showDetailPopup(context, proj, 'Project'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image
            if (imageUrl != null && imageUrl.isNotEmpty)
              Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _buildFallbackIcon(Icons.rocket_launch_outlined),
              )
            else
              _buildFallbackIcon(Icons.rocket_launch_outlined),

            // Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.8),
                    ],
                  ),
                ),
              ),
            ),

            // Text Content
            Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    proj.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    proj.description ?? "",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            // Verification Badge
            if (proj.verificationStatus == 'verified')
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_user_rounded,
                    size: 14,
                    color: Color(0xFF00FF94),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackIcon(IconData icon) {
    return Container(
      color: Colors.white.withOpacity(0.05),
      alignment: Alignment.center,
      child: Icon(icon, size: 32, color: Colors.white24),
    );
  }

  Widget _buildProfessionalEducation(List<EducationModel> educations) {
    if (educations.isEmpty) return const SizedBox.shrink();
    const int initialLimit = 2;
    final displayEducations =
        _showAllEducation ? educations : educations.take(initialLimit).toList();

    return Column(
      children: [
        ...displayEducations.map((edu) => _buildStyledProfessionalItem(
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
            )),
        if (educations.length > initialLimit)
          _buildToggleButton(
            _showAllEducation,
            () => setState(() => _showAllEducation = !_showAllEducation),
          ),
      ],
    );
  }
}
