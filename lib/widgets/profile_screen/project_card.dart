import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/project_model.dart';
import '../../widgets/forms/edit_project_screen.dart';
import '../../services/api_service.dart';
import '../../widgets/common/proof_dialog.dart';
import 'package:flutter/material.dart';

class ProjectCard extends StatefulWidget {
  final ProjectModel project;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool? isInPortfolio;
  final VoidCallback? onVisibilityToggle;

  const ProjectCard({
    super.key,
    required this.project,
    this.isSelected = false,
    this.onTap,
    this.isInPortfolio,
    this.onVisibilityToggle,
  });

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  late bool isVisible;

  @override
  void initState() {
    super.initState();
    isVisible = widget.project.isVisible;
  }

  @override
  void didUpdateWidget(ProjectCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.project.isVisible != oldWidget.project.isVisible) {
      isVisible = widget.project.isVisible;
    }
  }

  String _formatDateRange() {
    if (widget.project.startYear == null) return '';
    final start = widget.project.startYear!;
    if (widget.project.currentlyWorking) return '$start — Present';
    final end = widget.project.endYear ?? '';
    return end.isNotEmpty ? '$start — $end' : start;
  }

  // Update the build method in your ProjectCard widget
// Replace the entire Widget build method with this:

  Widget build(BuildContext context) {
    final bool isActive = widget.isInPortfolio ?? isVisible;
    const Color kMidnight = Color(0xFF0A0F1C);
    const Color kActiveBorder = Color(0xFF4A5565);

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width:
            280, // Fixed width as per "keep the size fix" request for horizontal list
        height: 250, // Fixed height
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              color: kMidnight,
              border: Border.all(
                color:
                    isActive ? kActiveBorder : Colors.white.withOpacity(0.05),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image/Preview Area (Fixed Height)
                Container(
                  height: 140, // Fixed height image area
                  width: double.infinity,
                  color: Colors.blueGrey.withOpacity(0.1),
                  child: (widget.project.media.isNotEmpty ||
                          widget.project.image != null)
                      ? CachedNetworkImage(
                          imageUrl: widget.project.media.isNotEmpty
                              ? widget.project.media[0]
                              : widget.project.image!,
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

                // Content Section
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.project.title,
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // Visibility/Edit Actions
                            _buildActionIcons(isActive),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Date & Verification Row
                        Row(
                          children: [
                            if (_formatDateRange().isNotEmpty) ...[
                              Text(
                                _formatDateRange(),
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white54,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            _buildVerificationTag(),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Description (Fixed 2 lines)
                        if (widget.project.description != null)
                          Expanded(
                            child: Text(
                              widget.project.description!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: Colors.white70,
                                height: 1.4,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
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
          Icons.rocket_launch_rounded,
          size: 40,
          color: Colors.white24,
        ),
      ),
    );
  }

  Widget _buildVerificationTag() {
    final isVerified =
        widget.project.verificationStatus.toLowerCase() == 'approved' ||
            widget.project.verificationStatus.toLowerCase() == 'verified';

    if (isVerified) {
      return GestureDetector(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => ProofDialog(itemId: widget.project.id),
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
              const Icon(Icons.verified, size: 10, color: Colors.greenAccent),
              const SizedBox(width: 4),
              Text(
                'PROOF',
                style: GoogleFonts.inter(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: Colors.greenAccent,
                ),
              ),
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
        child: Text(
          'UNVERIFIED',
          style: GoogleFonts.inter(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: Colors.white38,
          ),
        ),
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
                  await ApiService().updateProject(
                      widget.project.id, {'isVisible': isVisible});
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
        if (widget.project.verificationStatus.toLowerCase() != 'approved' &&
            widget.project.verificationStatus.toLowerCase() != 'verified') ...[
          const SizedBox(width: 20),
          GestureDetector(
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          EditProjectScreen(project: widget.project)));
            },
            child: const Icon(Icons.edit_outlined,
                size: 20, color: Colors.white30),
          ),
        ],
      ],
    );
  }
}
