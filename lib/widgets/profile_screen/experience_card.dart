import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/experience_model.dart';
import '../../services/api_service.dart';
import '../../widgets/forms/edit_exprience_screen.dart';
import '../../widgets/common/proof_dialog.dart';

class ExperienceCard extends StatefulWidget {
  final ExperienceModel experience;
  final bool? isInPortfolio;
  final VoidCallback? onTap;
  final VoidCallback? onVisibilityToggle;

  const ExperienceCard({
    super.key,
    required this.experience,
    this.isInPortfolio,
    this.onTap,
    this.onVisibilityToggle,
  });

  @override
  State<ExperienceCard> createState() => _ExperienceCardState();
}

class _ExperienceCardState extends State<ExperienceCard> {
  late bool isVisible;

  @override
  void initState() {
    super.initState();
    isVisible = widget.experience.isVisible;
  }

  @override
  void didUpdateWidget(ExperienceCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.experience.isVisible != oldWidget.experience.isVisible) {
      isVisible = widget.experience.isVisible;
    }
  }

  String _formatDateRange() {
    final startYear = widget.experience.startYear.toString();
    if (widget.experience.currentlyWorking) {
      return '$startYear — Present';
    }
    final endYear = widget.experience.endYear?.toString() ?? '';
    return '$startYear — $endYear';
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
              // Image Area (Fixed Height)
              Container(
                height: 120,
                width: double.infinity,
                color: Colors.blueGrey.withOpacity(0.1),
                child: widget.experience.media.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: widget.experience.media[0],
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorWidget: (context, error, stackTrace) =>
                            _buildPlaceholderIcon(),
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
                    // Title
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.experience.title,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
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
                      widget.experience.company,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Date & Verification Row
                    Row(
                      children: [
                        Text(
                          _formatDateRange(),
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: Colors.white54,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildVerificationTag(),
                      ],
                    ),

                    if (widget.experience.description != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        widget.experience.description!,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Colors.white60,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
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
          Icons.business_center_rounded,
          size: 32,
          color: Colors.white24,
        ),
      ),
    );
  }

  Widget _buildVerificationTag() {
    final isVerified =
        widget.experience.verificationStatus.toLowerCase() == 'approved' ||
            widget.experience.verificationStatus.toLowerCase() == 'verified';
    if (isVerified) {
      return GestureDetector(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => ProofDialog(itemId: widget.experience.id),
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
                  await ApiService().updateExperience(
                      widget.experience.id, {'isVisible': isVisible});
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
        if (widget.experience.verificationStatus.toLowerCase() != 'approved' &&
            widget.experience.verificationStatus.toLowerCase() !=
                'verified') ...[
          const SizedBox(width: 20),
          GestureDetector(
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          EditExperienceScreen(experience: widget.experience)));
            },
            child: const Icon(Icons.edit_outlined,
                size: 20, color: Colors.white30),
          ),
        ],
      ],
    );
  }
}
