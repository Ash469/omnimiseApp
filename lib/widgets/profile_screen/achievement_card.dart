import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/achievement_model.dart';
import '../../services/api_service.dart';
import '../../widgets/common/proof_dialog.dart';
import '../forms/edit_achievement_screen.dart';

class AchievementCard extends StatefulWidget {
  final AchievementModel achievement;
  final VoidCallback? onTap;
  final bool? isInPortfolio;
  final VoidCallback? onVisibilityToggle;

  const AchievementCard({
    super.key,
    required this.achievement,
    this.onTap,
    this.isInPortfolio,
    this.onVisibilityToggle,
  });

  @override
  State<AchievementCard> createState() => _AchievementCardState();
}

class _AchievementCardState extends State<AchievementCard> {
  late bool isVisible;

  @override
  void initState() {
    super.initState();
    isVisible = true; // Default to visible if not present in model
  }

  @override
  void didUpdateWidget(AchievementCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update if needed when model changes
  }

  @override
  Widget build(BuildContext context) {
    final bool isActive = widget.isInPortfolio ?? isVisible;
    const Color kMidnight = Color(0xFF0A0F1C);
    const Color kActiveBorder = Color(0xFF4A5565);

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: kMidnight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? kActiveBorder : Colors.white.withOpacity(0.05),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Area (Fixed Height) - Using media if available, or placeholder
              Container(
                height: 120,
                width: double.infinity,
                color: Colors.blueGrey.withOpacity(0.1),
                child: widget.achievement.media.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: widget.achievement.media[0],
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: Colors.white10),
                      )
                    : _buildPlaceholderIcon(),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Achievement Title
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.achievement.title,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _buildActionIcons(isActive),
                      ],
                    ),

                    const SizedBox(height: 4),
                    Text(
                      widget.achievement.issuer,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),

                    // Verification Row
                    Row(
                      children: [
                        _buildVerificationTag(),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
      ),
      child: const Center(
        child: Icon(
          Icons.emoji_events_rounded,
          size: 32,
          color: Colors.white24,
        ),
      ),
    );
  }

  Widget _buildVerificationTag() {
    final isVerified =
        widget.achievement.verificationStatus.toLowerCase() == 'approved' ||
            widget.achievement.verificationStatus.toLowerCase() == 'verified';
    if (isVerified) {
      return GestureDetector(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => ProofDialog(itemId: widget.achievement.id),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.green.withOpacity(0.3), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified_rounded,
                  size: 10, color: Colors.greenAccent),
              const SizedBox(width: 4),
              Text('PROOF',
                  style: GoogleFonts.inter(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.greenAccent)),
            ],
          ),
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text('UNVERIFIED',
            style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: Colors.white38)),
      );
    }
  }

  Widget _buildActionIcons(bool isActive) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: widget.onVisibilityToggle ??
              () async {
                setState(() => isVisible = !isVisible);
                try {
                  await ApiService().updateAchievement(
                      widget.achievement.id, {'isVisible': isVisible});
                } catch (e) {
                  setState(() => isVisible = !isVisible);
                }
              },
          child: Icon(
            (widget.isInPortfolio ?? isVisible)
                ? Icons.visibility_rounded
                : Icons.visibility_off_rounded,
            size: 20,
            color: (widget.isInPortfolio ?? isVisible)
                ? const Color(0xFFDFFF00)
                : Colors.white70,
          ),
        ),
        if (widget.achievement.verificationStatus.toLowerCase() != 'approved' &&
            widget.achievement.verificationStatus.toLowerCase() !=
                'verified') ...[
          const SizedBox(width: 20),
          GestureDetector(
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => EditAchievementScreen(
                          achievement: widget.achievement)));
            },
            child: const Icon(Icons.edit_outlined,
                size: 20, color: Colors.white30),
          ),
        ],
      ],
    );
  }
}
