import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/experience_model.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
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

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        // margin: const EdgeInsets.only(bottom: 12),
        // decoration: BoxDecoration(
        //   gradient: isActive
        //       ? const LinearGradient(
        //           colors: [
        //             Color(0xFFF0FDFA),
        //             Color(0xFFE6FAF5),
        //           ],
        //           begin: Alignment.topLeft,
        //           end: Alignment.bottomRight,
        //         )
        //       : null,
        //   color: isActive ? null : Colors.white.withOpacity(0.5),
        //   borderRadius: BorderRadius.circular(20),
        //   border: Border.all(
        //     color: isActive
        //         ? const Color(0xFF00E676)
        //         : Colors.grey.withOpacity(0.2),
        //     width: isActive ? 2 : 1,
        //   ),
        //   boxShadow: isActive
        //       ? [
        //           BoxShadow(
        //             color: const Color(0xFF00E676).withOpacity(0.2),
        //             blurRadius: 20,
        //             offset: const Offset(0, 10),
        //           ),
        //         ]
        //       : [
        //           BoxShadow(
        //             color: Colors.black.withOpacity(0.03),
        //             blurRadius: 8,
        //             offset: const Offset(0, 4),
        //           ),
        //         ],
        // ),
        decoration: BoxDecoration(
          color: isActive
              ?const Color(0xFF1A1A2E)
              : const Color(0xFF1A1A2E).withOpacity(0.7) ,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? AppColors.accent : Colors.grey.withOpacity(0.2),
            width: isActive ? 2 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Glassmorphism overlay
              if (isActive)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.1),
                          Colors.transparent,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),

              Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon Container
                    // Container(
                    //   width: 48,
                    //   height: 48,
                    //   decoration: BoxDecoration(
                    //     gradient: const LinearGradient(
                    //       colors: [
                    //         Color(0xFF00E676),
                    //         Color(0xFF00D9FF),
                    //       ],
                    //       begin: Alignment.topLeft,
                    //       end: Alignment.bottomRight,
                    //     ),
                    //     borderRadius: BorderRadius.circular(14),
                    //     boxShadow: isActive
                    //         ? [
                    //             BoxShadow(
                    //               color:
                    //                   const Color(0xFF00E676).withOpacity(0.3),
                    //               blurRadius: 12,
                    //               offset: const Offset(0, 4),
                    //             ),
                    //           ]
                    //         : [],
                    //   ),
                    //   child: ClipRRect(
                    //     borderRadius: BorderRadius.circular(14),
                    //     child: (widget.experience.media.isNotEmpty ||
                    //             widget.experience.logo != null)
                    //         ? Image.network(
                    //             widget.experience.media.isNotEmpty
                    //                 ? widget.experience.media[0]
                    //                 : widget.experience.logo!,
                    //             fit: BoxFit.cover,
                    //             errorBuilder: (context, error, stackTrace) =>
                    //                 Icon(
                    //               Icons.business_center_rounded,
                    //               size: 24,
                    //               color: isActive
                    //                   ? Colors.white
                    //                   : Colors.grey.shade600,
                    //             ),
                    //           )
                    //         : Icon(
                    //             Icons.business_center_rounded,
                    //             size: 24,
                    //             color: isActive
                    //                 ? Colors.white
                    //                 : Colors.grey.shade600,
                    //           ),
                    //   ),
                    // ),

                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.accent.withOpacity(0.15)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isActive ? AppColors.accent : Colors.grey.shade300,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.business_center_rounded,
                        size: 22,
                        color: isActive ? AppColors.accent : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title Row
                          Padding(
                            padding: const EdgeInsets.only(right: 60),
                            child: Text(
                              widget.experience.title,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: isActive
                                    ? const Color(0xFF1A1A1A)
                                    : Colors.grey.shade800,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Verification Badge
                          if (widget.experience.verificationStatus
                                      .toLowerCase() ==
                                  'approved' ||
                              widget.experience.verificationStatus
                                      .toLowerCase() ==
                                  'verified')
                            GestureDetector(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => ProofDialog(
                                    itemId: widget.experience.id,
                                  ),
                                );
                              },
                              // child: Container(
                              //   padding: const EdgeInsets.symmetric(
                              //       horizontal: 10, vertical: 5),
                              //   decoration: BoxDecoration(
                              //     gradient: const LinearGradient(
                              //       colors: [
                              //         Color(0xFF00E676),
                              //         Color(0xFF00D9FF),
                              //       ],
                              //     ),
                              //     borderRadius: BorderRadius.circular(20),
                              //     boxShadow: [
                              //       BoxShadow(
                              //         color: const Color(0xFF00E676)
                              //             .withOpacity(0.3),
                              //         blurRadius: 8,
                              //         offset: const Offset(0, 2),
                              //       ),
                              //     ],
                              //   ),
                              //   child: Row(
                              //     mainAxisSize: MainAxisSize.min,
                              //     children: [
                              //       const Icon(
                              //         Icons.verified,
                              //         size: 12,
                              //         color: Colors.white,
                              //       ),
                              //       const SizedBox(width: 4),
                              //       Text(
                              //         'VERIFIED',
                              //         style: GoogleFonts.inter(
                              //           fontSize: 9,
                              //           fontWeight: FontWeight.w700,
                              //           color: Colors.white,
                              //           letterSpacing: 0.5,
                              //         ),
                              //       ),
                              //     ],
                              //   ),
                              // ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.primary,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified_rounded,
                                      size: 12,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'VERIFIED',
                                      style: GoogleFonts.inter(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                widget.experience.verificationStatus
                                    .toUpperCase(),
                                style: GoogleFonts.inter(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey.shade600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),

                          const SizedBox(height: 8),

                          // Company
                          Text(
                            widget.experience.company,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF128C7E),
                            ),
                          ),

                          // Date
                          const SizedBox(height: 4),
                          Text(
                            _formatDateRange(),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade600,
                            ),
                          ),

                          // Description
                          if (widget.experience.description != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              widget.experience.description!,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: Colors.grey.shade700,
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

              // Action Icons
              Positioned(
                top: 12,
                right: 12,
                child: Row(
                  children: [
                    // Visibility Toggle
                    GestureDetector(
                      onTap: widget.onVisibilityToggle ??
                          () async {
                            setState(() => isVisible = !isVisible);
                            try {
                              await ApiService().updateExperience(
                                  widget.experience.id,
                                  {'isVisible': isVisible});
                            } catch (e) {
                              setState(() => isVisible = !isVisible);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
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
                          color: (widget.isInPortfolio ?? isVisible)
                              ? const Color(0xFF00E676).withOpacity(0.2)
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          (widget.isInPortfolio ?? isVisible)
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                          size: 18,
                          color: (widget.isInPortfolio ?? isVisible)
                              ? const Color(0xFF00E676)
                              : Colors.grey.shade600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Edit Button
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditExperienceScreen(
                                experience: widget.experience),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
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
  //     borderRadius: BorderRadius.circular(12),
  //     color: Colors.transparent,
  //     child: Container(
  //       decoration: BoxDecoration(
  //         color: isActive ? Colors.white : AppColors.background,
  //         borderRadius: BorderRadius.circular(12),
  //         border: Border.all(
  //           color: isActive
  //               ? const Color(0xFF00E676)
  //               : AppColors.border.withOpacity(0.5),
  //           width: isActive ? 1.5 : 1.0,
  //         ),
  //       ),
  //       child: Stack(
  //         children: [
  //           Padding(
  //             padding: const EdgeInsets.all(13),
  //             child: Row(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 /// Left Business Icon
  //                 Container(
  //                   width: 36,
  //                   height: 36,
  //                   decoration: BoxDecoration(
  //                     color: Colors.white,
  //                     borderRadius: BorderRadius.circular(8),
  //                     border: Border.all(color: Colors.grey.withOpacity(0.5)),
  //                   ),
  //                   child: const Icon(
  //                     Icons.business,
  //                     size: 22,
  //                     color: Colors.black87,
  //                   ),
  //                 ),
  //                 const SizedBox(width: 12),
  //
  //                 /// Content
  //                 Expanded(
  //                   child: Column(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       /// Title + Verified
  //                       Row(
  //                         crossAxisAlignment: CrossAxisAlignment.center,
  //                         children: [
  //                           Flexible(
  //                             child: Padding(
  //                               padding: const EdgeInsets.only(
  //                                   right: 60), // Space for icons
  //                               child: Text(
  //                                 widget.experience.title,
  //                                 style: AppTextStyles.bodyMedium.copyWith(
  //                                   fontWeight: FontWeight.w600,
  //                                   fontSize: 13,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                       const SizedBox(height: 4),
  //
  //                       /// Dynamic Verification Status
  //                       if (widget.experience.verificationStatus
  //                                   .toLowerCase() ==
  //                               'approved' ||
  //                           widget.experience.verificationStatus
  //                                   .toLowerCase() ==
  //                               'verified')
  //                         GestureDetector(
  //                           onTap: () {
  //                             showDialog(
  //                               context: context,
  //                               builder: (context) => ProofDialog(
  //                                 itemId: widget.experience.id,
  //                               ),
  //                             );
  //                           },
  //                           child: Container(
  //                             padding: const EdgeInsets.symmetric(
  //                                 horizontal: 6, vertical: 3),
  //                             decoration: BoxDecoration(
  //                               color: AppColors.lightGreen,
  //                               borderRadius: BorderRadius.circular(4),
  //                             ),
  //                             child: Row(
  //                               mainAxisSize: MainAxisSize.min,
  //                               children: [
  //                                 Text(
  //                                   widget.experience.verificationStatus
  //                                       .toUpperCase(),
  //                                   style: AppTextStyles.caption.copyWith(
  //                                     color: AppColors.primary,
  //                                     fontWeight: FontWeight.w600,
  //                                     fontSize: 10,
  //                                   ),
  //                                 ),
  //                                 const SizedBox(width: 4),
  //                                 const Icon(Icons.info_outline,
  //                                     size: 10, color: AppColors.primary),
  //                               ],
  //                             ),
  //                           ),
  //                         )
  //                       else
  //                         Container(
  //                           padding: const EdgeInsets.symmetric(
  //                               horizontal: 6, vertical: 3),
  //                           decoration: BoxDecoration(
  //                             color: Colors.grey[200],
  //                             borderRadius: BorderRadius.circular(4),
  //                           ),
  //                           child: Text(
  //                             widget.experience.verificationStatus
  //                                 .toUpperCase(),
  //                             style: AppTextStyles.caption.copyWith(
  //                               color: Colors.grey[700],
  //                               fontWeight: FontWeight.w600,
  //                               fontSize: 10,
  //                             ),
  //                           ),
  //                         ),
  //
  //                       const SizedBox(height: 6),
  //
  //                       /// Company
  //                       Text(
  //                         widget.experience.company,
  //                         style: AppTextStyles.bodySmall.copyWith(
  //                           color: AppColors.primary,
  //                           fontSize: 13,
  //                         ),
  //                       ),
  //
  //                       /// Date
  //                       Text(
  //                         _formatDateRange(),
  //                         style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
  //                       ),
  //
  //                       /// Description
  //                       if (widget.experience.description != null) ...[
  //                         const SizedBox(height: 6),
  //                         Text(
  //                           widget.experience.description!,
  //                           style:
  //                               AppTextStyles.bodySmall.copyWith(fontSize: 12),
  //                         ),
  //                       ],
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //
  //           /// Absolute Icon Positioning
  //           Positioned(
  //             top: 8,
  //             right: 8,
  //             child: Row(
  //               children: [
  //                 /// Eye
  //                 IconButton(
  //                   padding: EdgeInsets.zero,
  //                   constraints: const BoxConstraints(),
  //                   onPressed: widget.onVisibilityToggle ??
  //                       () async {
  //                         setState(() => isVisible = !isVisible);
  //                         try {
  //                           await ApiService().updateExperience(
  //                               widget.experience.id, {'isVisible': isVisible});
  //                         } catch (e) {
  //                           setState(() => isVisible = !isVisible);
  //                           if (mounted) {
  //                             ScaffoldMessenger.of(context).showSnackBar(
  //                               SnackBar(
  //                                   content: Text(
  //                                       'Failed to update visibility: $e')),
  //                             );
  //                           }
  //                         }
  //                       },
  //                   icon: Icon(
  //                     (widget.isInPortfolio ?? isVisible)
  //                         ? Icons.remove_red_eye_outlined
  //                         : Icons.visibility_off_outlined,
  //                     size: 20,
  //                     color: (widget.isInPortfolio ?? isVisible)
  //                         ? const Color(0xFF00E676)
  //                         : AppColors.iconGray,
  //                   ),
  //                 ),
  //                 const SizedBox(width: 8),
  //
  //                 /// Edit
  //                 IconButton(
  //                   padding: EdgeInsets.zero,
  //                   constraints: const BoxConstraints(),
  //                   onPressed: () {
  //                     Navigator.push(
  //                       context,
  //                       MaterialPageRoute(
  //                         builder: (_) => EditExperienceScreen(
  //                             experience: widget.experience),
  //                       ),
  //                     );
  //                   },
  //                   icon: const Icon(
  //                     Icons.edit_outlined,
  //                     size: 20,
  //                     color: AppColors.iconGray,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}
