import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/education_model.dart';
import '../models/experience_model.dart';
import '../models/project_model.dart';
import '../models/user_model.dart';
import '../providers/follow_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class PortfolioSharedWidgets {
  static Widget buildCompactHeader(UserModel user, String roleTitle,
      String roleDescription, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(20),
      // No background color, inherits form parent (Already dark)
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: CircleAvatar(
              radius: 32,
              backgroundColor: const Color(0xFF0A0F1C),
              backgroundImage:
                  (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                      ? CachedNetworkImageProvider(user.avatarUrl!)
                      : null,
              child: (user.avatarUrl == null || user.avatarUrl!.isEmpty)
                  ? Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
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
                  user.name,
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (roleTitle.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      roleTitle,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFDFFF00), // Lime accent
                      ),
                    ),
                  ),
                if (roleDescription.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      roleDescription,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        height: 1.5,
                        color: Colors.white70,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Simplified Professional Item (Clean Row)
  static Widget buildProfessionalItem(
    BuildContext context,
    String title,
    String subtitle,
    String start,
    String end,
    String description,
    bool isDarkMode, {
    String? imageUrl,
    String verificationStatus = 'unverified',
    VoidCallback? onVerifyTap,
  }) {
    final bool isVerified = verificationStatus == 'verified';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline dot / Small Logo
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: imageUrl != null && imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => const SizedBox(),
                      placeholder: (_, __) => Container(color: Colors.white10),
                    )
                  : const Center(
                      child:
                          Icon(Icons.circle, size: 8, color: Colors.white38)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (start.isNotEmpty)
                      Text(
                        end.isEmpty || end == "Present" ? "Present" : start,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.white38,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color:
                        const Color(0xFFDFFF00).withOpacity(0.8), // Lime tint
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      height: 1.5,
                      color: Colors.white54,
                    ),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                // Verification Button
                if (isVerified) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onVerifyTap,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.verified_user_rounded,
                            size: 14, color: Color(0xFF00FF94)),
                        const SizedBox(width: 6),
                        Text(
                          "View Official Proof",
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF00FF94),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Keeping buildCompactActionButtons but simplified if not heavily used
  static Widget buildCompactActionButtons(
    VoidCallback onConnect,
    VoidCallback onDocument,
    bool isDarkMode,
  ) {
    return const SizedBox.shrink(); // Previously commented out in CompanyView
  }

  static Widget buildFollowButtonOnly(
    String userId,
    bool isDarkMode,
    WidgetRef ref,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        child: _FollowButton(
          userId: userId,
          isDarkMode: isDarkMode,
          ref: ref,
        ),
      ),
    );
  }

  static Widget buildCompactActionButtonsWithFollow(
    VoidCallback onConnect,
    VoidCallback onDocument,
    String userId,
    bool isDarkMode,
    WidgetRef ref,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: _FollowButton(
              userId: userId,
              isDarkMode: isDarkMode,
              ref: ref,
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildExperienceCard(
    ExperienceModel exp,
    bool isDarkMode,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDarkMode
            ? const Color(0xFF1E1E1E)
            : const Color.fromARGB(255, 200, 200, 200),
        borderRadius: BorderRadius.circular(25),
        boxShadow: isDarkMode
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.grey[300]!,
                  offset: const Offset(8, 8),
                  blurRadius: 15,
                ),
                const BoxShadow(
                  color: Colors.white,
                  offset: Offset(-8, -8),
                  blurRadius: 15,
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00D9FF), Color(0xFF0095FF)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: (exp.media.isNotEmpty || exp.logo != null)
                      ? CachedNetworkImage(
                          imageUrl:
                              exp.media.isNotEmpty ? exp.media[0] : exp.logo!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorWidget: (context, error, stackTrace) =>
                              const Center(
                            child: Icon(
                              Icons.work_outline_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          placeholder: (_, __) =>
                              Container(color: Colors.white10),
                        )
                      : const Center(
                          child: Icon(
                            Icons.work_outline_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exp.title,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color:
                            isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exp.company,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF2D2D2D) : Colors.grey[50],
              borderRadius: BorderRadius.circular(14),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${exp.startYear} - ${exp.currentlyWorking ? 'Present' : exp.endYear}",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: 14,
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      exp.location ?? "Remote",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildProjectCard(
    ProjectModel proj,
    bool isDarkMode,
  ) {
    return Container(
      width: 190,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: isDarkMode
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.grey[400]!,
                  offset: const Offset(8, 8),
                  blurRadius: 15,
                ),
                const BoxShadow(
                  color: Colors.white,
                  offset: Offset(-8, -8),
                  blurRadius: 15,
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            Container(
              height: 210,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: proj.image != null
                      ? [Colors.grey[300]!, Colors.grey[400]!]
                      : [
                          Color(proj.title.hashCode % 0xFFFFFF | 0xFF000000),
                          Color((proj.title.hashCode * 2) % 0xFFFFFF |
                              0xFF000000),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: (proj.media.isNotEmpty || proj.image != null)
                  ? CachedNetworkImage(
                      imageUrl:
                          proj.media.isNotEmpty ? proj.media[0] : proj.image!,
                      fit: BoxFit.cover,
                      errorWidget: (context, error, stackTrace) => Center(
                        child: Icon(
                          Icons.rocket_launch_rounded,
                          size: 50,
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                      placeholder: (_, __) => Container(color: Colors.white10),
                    )
                  : Center(
                      child: Icon(
                        Icons.rocket_launch_rounded,
                        size: 50,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.8),
                      Colors.black.withOpacity(0.6),
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      proj.title,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (proj.startYear != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        "${proj.startYear} - ${proj.currentlyWorking ? 'Present' : proj.endYear ?? ''}",
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget buildEducationCard(
    EducationModel edu,
    bool isDarkMode,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDarkMode
            ? const Color(0xFF1E1E1E)
            : const Color.fromARGB(255, 200, 200, 200),
        borderRadius: BorderRadius.circular(25),
        boxShadow: isDarkMode
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.grey[300]!,
                  offset: const Offset(8, 8),
                  blurRadius: 15,
                ),
                const BoxShadow(
                  color: Colors.white,
                  offset: Offset(-8, -8),
                  blurRadius: 15,
                ),
              ],
      ),
      child: Row(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF9D50BB), Color(0xFF6E48AA)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: (edu.media.isNotEmpty || edu.logo != null)
                  ? CachedNetworkImage(
                      imageUrl: edu.media.isNotEmpty ? edu.media[0] : edu.logo!,
                      fit: BoxFit.cover,
                      errorWidget: (context, error, stackTrace) => const Icon(
                        Icons.school_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                      placeholder: (_, __) => Container(color: Colors.white10),
                    )
                  : const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  edu.degree ?? "Degree",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  edu.school,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color:
                        isDarkMode ? Colors.grey[400] : const Color(0xFF666666),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? const Color(0xFF2D2D2D)
                        : const Color(0xFFF0F0F0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "Class of ${edu.endYear}",
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isDarkMode
                          ? Colors.grey[400]
                          : const Color(0xFF666666),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FollowButton extends ConsumerWidget {
  final String userId;
  final bool isDarkMode;
  final WidgetRef ref;

  const _FollowButton({
    required this.userId,
    required this.isDarkMode,
    required this.ref,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final followState = ref.watch(followProvider(
      (targetId: userId, targetType: 'User'),
    ));

    return GestureDetector(
      onTap: followState.isLoading
          ? null
          : () async {
              try {
                await ref
                    .read(followProvider(
                      (targetId: userId, targetType: 'User'),
                    ).notifier)
                    .toggleFollow();
              } catch (e) {
                // ignore
              }
            },
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: followState.isFollowing
              ? Colors.white.withOpacity(0.1)
              : const Color(0xFFDFFF00), // Lime
          borderRadius: BorderRadius.circular(12),
          border: followState.isFollowing
              ? Border.all(color: Colors.white24)
              : null,
        ),
        alignment: Alignment.center,
        child: followState.isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.black),
              )
            : Text(
                followState.isFollowing ? "Following" : "Follow",
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: followState.isFollowing ? Colors.white : Colors.black,
                ),
              ),
      ),
    );
  }
}
