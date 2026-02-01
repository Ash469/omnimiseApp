import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user_model.dart';
import '../models/experience_model.dart';
import '../models/education_model.dart';
import '../models/project_model.dart';
import '../models/post_model.dart';
import '../providers/posts_provider.dart';
import '../utils/colors.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

class PortfolioSocialView extends ConsumerStatefulWidget {
  final UserModel user;
  final List<ExperienceModel> experiences;
  final List<ProjectModel> projects;
  final List<EducationModel> educations;
  final bool isDarkMode;
  final String roleTitle;
  final String roleDescription;
  final String roleId;
  final String username;
  final Widget? followAction;

  const PortfolioSocialView({
    super.key,
    required this.user,
    required this.experiences,
    required this.projects,
    required this.educations,
    required this.isDarkMode,
    required this.roleTitle,
    required this.roleDescription,
    required this.roleId,
    required this.username,
    this.followAction,
  });

  @override
  ConsumerState<PortfolioSocialView> createState() =>
      _PortfolioSocialViewState();
}

class _PortfolioSocialViewState extends ConsumerState<PortfolioSocialView> {
  int _selectedTab = 0; // 0=POSTS, 1=EXPERIENCE, 2=PROJECTS, 3=EDUCATION

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildProfileCard(),
        _buildCategoryIcons(),
        _buildTabBar(),
        _buildTabContent(),
      ],
    );
  }

  Widget _buildProfileCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.Green, width: 2),
                ),
                padding: const EdgeInsets.all(4),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: (widget.user.avatarUrl != null &&
                            widget.user.avatarUrl!.isNotEmpty)
                        ? DecorationImage(
                            image: CachedNetworkImageProvider(
                                widget.user.avatarUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: (widget.user.avatarUrl == null ||
                          widget.user.avatarUrl!.isEmpty)
                      ? Center(
                          child: Text(
                            widget.user.name.isNotEmpty
                                ? widget.user.name[0].toUpperCase()
                                : '?',
                            style: GoogleFonts.merriweather(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.user.name,
                      style: GoogleFonts.merriweather(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '@${widget.user.username}',
                      style: GoogleFonts.merriweather(
                        fontSize: 14,
                        color: AppColors.Green.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.purple.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: Colors.purple.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        widget.roleTitle.toUpperCase(),
                        style: GoogleFonts.spaceMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.followAction != null) widget.followAction!,
            ],
          ),
          if (widget.roleDescription.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              widget.roleDescription,
              style: GoogleFonts.merriweather(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.7),
                height: 1.6,
              ),
            ),
          ],
          _buildSocialLinksHeader(),
        ],
      ),
    );
  }

  Widget _buildSocialLinksHeader() {
    final links = widget.user.socialLinks;
    final customLinks = widget.user.customLinks;
    if (links == null && (customLinks == null || customLinks.isEmpty)) {
      return const SizedBox.shrink();
    }

    final List<Widget> socialIcons = [];
    final platforms = [
      'github',
      'linkedin',
      'twitter',
      'website',
      'dribbble',
      'leetcode',
      'codeforces',
      'hackerrank',
      'instagram',
      'facebook',
      'behance',
      'resume'
    ];

    for (final platform in platforms) {
      final url = links?.getFullUrl(platform);
      if (url != null) {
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
          case 'facebook':
            icon =  FontAwesomeIcons.facebook;
            break;
          case 'behance':
            icon = FontAwesomeIcons.behance;
            break;
          case 'resume':
            icon = Icons.description_rounded;
            break;
          case 'instagram':
            icon = FontAwesomeIcons.instagram;
            break;
          default:
            icon = Icons.link_rounded;
        }
        socialIcons.add(_buildCircularSocialIcon(icon, url));
      }
    }

    if (customLinks != null) {
      for (var link in customLinks) {
        socialIcons.add(_buildCircularSocialIcon(Icons.link_rounded, link.url));
      }
    }

    if (socialIcons.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 16),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: socialIcons,
      ),
    );
  }

  Widget _buildCircularSocialIcon(IconData icon, String url) {
    // Extract handle for display
    String display = url;
    if (display.endsWith('/'))
      display = display.substring(0, display.length - 1);
    display = display.split('/').last;
    if (display.length > 15) display = "${display.substring(0, 12)}...";

    return GestureDetector(
      onTap: () async {
        final uri = Uri.parse(url.startsWith('http') ? url : 'https://$url');
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Icon(
              icon,
              color: Colors.white.withValues(alpha: 0.8),
              size: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            display,
            style: GoogleFonts.inter(
              fontSize: 9,
              color: Colors.white.withValues(alpha: 0.5),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryIcons() {
    return Container(
      height: 100,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildCategoryIcon(
            Icons.school_rounded,
            'Education',
            () => setState(() => _selectedTab = 3),
          ),
          _buildCategoryIcon(
            Icons.work_rounded,
            'Experience',
            () => setState(() => _selectedTab = 1),
          ),
          _buildCategoryIcon(
            Icons.rocket_launch_rounded,
            'Projects',
            () => setState(() => _selectedTab = 2),
          ),
          _buildCategoryIcon(
            Icons.public,
            'Highlights',
            () => setState(() => _selectedTab = 0),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryIcon(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Colors.purple, AppColors.Green],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(2),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF0A0F1C), // kMidnight
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.spaceMono(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.white.withValues(alpha: 0.8),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildTab(Icons.auto_awesome_rounded, 'Posts', 0),
          _buildTab(Icons.work_rounded, 'Exp', 1),
          _buildTab(Icons.rocket_launch_rounded, 'Projects', 2),
          _buildTab(Icons.school_rounded, 'Edu', 3),
        ],
      ),
    );
  }

  Widget _buildTab(IconData icon, String label, int index) {
    final isActive = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: isActive ? AppColors.Green : Colors.transparent),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isActive ? AppColors.Green : Colors.white38,
                size: 18,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.spaceMono(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: isActive ? AppColors.Green : Colors.white38,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    if (_selectedTab == 0) {
      final postsAsync = ref.watch(portfolioPostsProvider((
        identifier: widget.username,
        roleId: widget.roleId,
      )));

      return postsAsync.when(
        data: (posts) => posts.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'No posts for this role yet.',
                    style: GoogleFonts.merriweather(color: Colors.white38),
                  ),
                ),
              )
            : Column(
                children:
                    posts.map((post) => _buildSocialPostCard(post)).toList(),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
            child: Text('Error: $err',
                style: const TextStyle(color: Colors.white))),
      );
    } else if (_selectedTab == 1) {
      return Column(
        children: widget.experiences
            .map((exp) => _buildItemCard(
                  exp.title,
                  exp.company,
                  exp.location ?? 'Remote',
                  exp.startYear ?? "N/A",
                  exp.currentlyWorking ? "Present" : exp.endYear,
                  exp.description ?? "",
                  Icons.work_outline,
                  imageUrl: exp.media.isNotEmpty ? exp.media[0] : exp.logo,
                ))
            .toList(),
      );
    } else if (_selectedTab == 2) {
      return Column(
        children: widget.projects
            .map((proj) => _buildItemCard(
                  proj.title,
                  proj.url ?? 'No Link',
                  'Project',
                  proj.startYear ?? "N/A",
                  proj.currentlyWorking ? "Present" : proj.endYear,
                  proj.description ?? "",
                  Icons.rocket_launch_outlined,
                  imageUrl: proj.media.isNotEmpty ? proj.media[0] : proj.image,
                ))
            .toList(),
      );
    } else {
      return Column(
        children: widget.educations
            .map((edu) => _buildItemCard(
                  edu.degree ?? 'Degree',
                  edu.school,
                  'Education',
                  edu.startYear ?? "N/A",
                  edu.endYear ?? "N/A",
                  edu.description ?? "",
                  Icons.school_outlined,
                  imageUrl: edu.media.isNotEmpty ? edu.media[0] : edu.logo,
                ))
            .toList(),
      );
    }
  }

  Widget _buildSocialPostCard(PostModel post) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              post.content,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.9),
                height: 1.5,
              ),
            ),
          ),
          if (post.imageUrl != null) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CachedNetworkImage(
                  imageUrl: post.imageUrl!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 200,
                  placeholder: (_, __) => Container(color: Colors.white10),
                  errorWidget: (_, __, ___) => const Center(
                      child: Icon(Icons.error, color: Colors.white)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildItemCard(
    String title,
    String subtitle,
    String location,
    String? start,
    String? end,
    String description,
    IconData icon, {
    String? imageUrl,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.Green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.Green.withOpacity(0.3)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: imageUrl != null
                        ? CachedNetworkImage(
                            imageUrl: imageUrl,
                            width: 24,
                            height: 24,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) =>
                                Icon(icon, color: AppColors.Green, size: 24),
                            placeholder: (_, __) =>
                                Container(color: Colors.white10),
                          )
                        : Icon(icon, color: AppColors.Green, size: 24),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.merriweather(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: GoogleFonts.merriweather(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.Green.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (start != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_today_rounded,
                      size: 13, color: Colors.white60),
                  const SizedBox(width: 8),
                  Text(
                    "$start - $end",
                    style: GoogleFonts.spaceMono(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text("|", style: TextStyle(color: Colors.white12)),
                  const SizedBox(width: 8),
                  const Icon(Icons.location_on_rounded,
                      size: 13, color: Colors.white60),
                  const SizedBox(width: 4),
                  Text(
                    location,
                    style: GoogleFonts.spaceMono(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          if (description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Text(
                description,
                style: GoogleFonts.merriweather(
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.6),
                  height: 1.5,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
