import 'package:google_fonts/google_fonts.dart';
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

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: const Color(0xFFFF6B9D).withOpacity(0.3),
                    blurRadius: 25,
                    offset: const Offset(0, 12),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: isActive
                    ? const Color(0xFFFF6B9D)
                    : Colors.grey.withOpacity(0.2),
                width: isActive ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image/Preview Area
                Stack(
                  children: [
                    Container(
                      height: 130,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFFFF6B9D),
                            Color(0xFFC06C84),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Center(
                        child: (widget.project.media.isNotEmpty ||
                                widget.project.image != null)
                            ? Image.network(
                                widget.project.media.isNotEmpty
                                    ? widget.project.media[0]
                                    : widget.project.image!,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(
                                    Icons.rocket_launch_rounded,
                                    size: 48,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.rocket_launch_rounded,
                                  size: 48,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),

                    // Verification Badge
                    Positioned(
                      top: 12,
                      left: 12,
                      child: (widget.project.verificationStatus.toLowerCase() ==
                                  'approved' ||
                              widget.project.verificationStatus.toLowerCase() ==
                                  'verified')
                          ? GestureDetector(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => ProofDialog(
                                    itemId: widget.project.id,
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFFFFFF),
                                      Color(0xFFF5F5F5),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.verified,
                                      size: 14,
                                      color: Color(0xFFFF6B9D),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'VERIFIED',
                                      style: GoogleFonts.inter(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFFFF6B9D),
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                widget.project.verificationStatus.toUpperCase(),
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey.shade700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                    ),

                    // Action Icons
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Visibility Toggle
                          GestureDetector(
                            onTap: widget.onVisibilityToggle ??
                                () async {
                                  setState(() => isVisible = !isVisible);
                                  try {
                                    await ApiService().updateProject(
                                        widget.project.id,
                                        {'isVisible': isVisible});
                                  } catch (e) {
                                    setState(() => isVisible = !isVisible);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                'Failed to update visibility: $e')),
                                      );
                                    }
                                  }
                                },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                (widget.isInPortfolio ?? isVisible)
                                    ? Icons.visibility_rounded
                                    : Icons.visibility_off_rounded,
                                size: 18,
                                color: (widget.isInPortfolio ?? isVisible)
                                    ? const Color(0xFFFF6B9D)
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Edit Button
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditProjectScreen(
                                      project: widget.project),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Content Section
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Project Title
                      Text(
                        widget.project.title,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1A1A1A),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      // Date Range
                      if (_formatDateRange().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 12,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatDateRange(),
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],

                      // Description
                      if (widget.project.description != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          widget.project.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   final bool isActive = widget.isInPortfolio ?? isVisible;
  //
  //   return Material(
  //     elevation: isActive ? 8 : 0, // Increased elevation for 3D effect
  //     shadowColor:
  //         isActive ? AppColors.primary.withOpacity(0.3) : Colors.transparent,
  //     borderRadius: BorderRadius.circular(14),
  //     color: Colors.transparent,
  //     child: Container(
  //       decoration: BoxDecoration(
  //         color: isActive ? Colors.white : Colors.white.withOpacity(0.7),
  //         borderRadius: BorderRadius.circular(14),
  //         border: Border.all(
  //           color: isActive || widget.isSelected
  //               ? const Color(0xFF00E676)
  //               : AppColors.border.withOpacity(0.4),
  //           width: isActive || widget.isSelected ? 1.5 : 1,
  //         ),
  //       ),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           /// Top Image / Preview Area
  //           Stack(
  //             children: [
  //               Container(
  //                 height: 130,
  //                 width: double.infinity,
  //                 decoration: BoxDecoration(
  //                   color: AppColors.Green.withOpacity(0.4),
  //                   borderRadius: const BorderRadius.vertical(
  //                     top: Radius.circular(14),
  //                   ),
  //                 ),
  //                 child: const Center(
  //                   child: Icon(
  //                     Icons.layers_outlined,
  //                     size: 60,
  //                     color: AppColors.primary,
  //                   ),
  //                 ),
  //               ),
  //
  //               /// Dynamic Verification Status
  //               Positioned(
  //                 top: 10,
  //                 left: 10,
  //                 child: (widget.project.verificationStatus.toLowerCase() ==
  //                             'approved' ||
  //                         widget.project.verificationStatus.toLowerCase() ==
  //                             'verified')
  //                     ? GestureDetector(
  //                         onTap: () {
  //                           showDialog(
  //                             context: context,
  //                             builder: (context) => ProofDialog(
  //                               itemId: widget.project.id,
  //                             ),
  //                           );
  //                         },
  //                         child: Container(
  //                           padding: const EdgeInsets.symmetric(
  //                               horizontal: 10, vertical: 4),
  //                           decoration: BoxDecoration(
  //                             color: AppColors.primary,
  //                             borderRadius: BorderRadius.circular(20),
  //                           ),
  //                           child: Text(
  //                             widget.project.verificationStatus.toUpperCase(),
  //                             style: AppTextStyles.caption.copyWith(
  //                               color: Colors.white,
  //                               fontSize: 10,
  //                               fontWeight: FontWeight.w600,
  //                             ),
  //                           ),
  //                         ),
  //                       )
  //                     : Container(
  //                         padding: const EdgeInsets.symmetric(
  //                             horizontal: 10, vertical: 4),
  //                         decoration: BoxDecoration(
  //                           color: Colors.grey[300],
  //                           borderRadius: BorderRadius.circular(20),
  //                         ),
  //                         child: Text(
  //                           widget.project.verificationStatus.toUpperCase(),
  //                           style: AppTextStyles.caption.copyWith(
  //                             color: Colors.black87,
  //                             fontSize: 10,
  //                             fontWeight: FontWeight.w600,
  //                           ),
  //                         ),
  //                       ),
  //               ),
  //
  //               /// Absolute Icons at Top Right
  //               Positioned(
  //                 top: 4,
  //                 right: 4,
  //                 child: Row(
  //                   mainAxisSize: MainAxisSize.min,
  //                   children: [
  //                     /// Eye Icon
  //                     IconButton(
  //                       padding: EdgeInsets.zero,
  //                       constraints: const BoxConstraints(),
  //                       onPressed: widget.onVisibilityToggle ??
  //                           () async {
  //                             setState(() => isVisible = !isVisible);
  //                             try {
  //                               await ApiService().updateProject(
  //                                   widget.project.id,
  //                                   {'isVisible': isVisible});
  //                             } catch (e) {
  //                               setState(() => isVisible = !isVisible);
  //                               if (mounted) {
  //                                 ScaffoldMessenger.of(context).showSnackBar(
  //                                   SnackBar(
  //                                       content: Text(
  //                                           'Failed to update visibility: $e')),
  //                                 );
  //                               }
  //                             }
  //                           },
  //                       icon: Icon(
  //                         (widget.isInPortfolio ?? isVisible)
  //                             ? Icons.remove_red_eye_outlined
  //                             : Icons.visibility_off_outlined,
  //                         size: 20,
  //                         color: (widget.isInPortfolio ?? isVisible)
  //                             ? const Color(0xFF00E676)
  //                             : AppColors.iconGray,
  //                       ),
  //                     ),
  //                     const SizedBox(width: 4),
  //
  //                     /// Edit Icon
  //                     IconButton(
  //                       padding: EdgeInsets.zero,
  //                       constraints: const BoxConstraints(),
  //                       onPressed: () {
  //                         Navigator.push(
  //                           context,
  //                           MaterialPageRoute(
  //                             builder: (_) =>
  //                                 EditProjectScreen(project: widget.project),
  //                           ),
  //                         );
  //                       },
  //                       icon: const Icon(
  //                         Icons.edit_outlined,
  //                         size: 20,
  //                         color: AppColors.iconGray,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //
  //           /// Content
  //           Padding(
  //             padding: const EdgeInsets.all(14),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(
  //                   widget.project.title,
  //                   style: AppTextStyles.bodyMedium.copyWith(
  //                     fontWeight: FontWeight.w600,
  //                     fontSize: 14,
  //                   ),
  //                 ),
  //                 if (_formatDateRange().isNotEmpty) ...[
  //                   const SizedBox(height: 4),
  //                   Text(
  //                     _formatDateRange(),
  //                     style: AppTextStyles.caption.copyWith(
  //                       color: AppColors.textTertiary,
  //                       fontSize: 11,
  //                     ),
  //                   ),
  //                 ],
  //                 if (widget.project.description != null) ...[
  //                   const SizedBox(height: 6),
  //                   Text(
  //                     widget.project.description!,
  //                     maxLines: 2,
  //                     overflow: TextOverflow.ellipsis,
  //                     style: AppTextStyles.bodySmall.copyWith(
  //                       fontSize: 12,
  //                       color: AppColors.textSecondary,
  //                     ),
  //                   ),
  //                 ],
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}
