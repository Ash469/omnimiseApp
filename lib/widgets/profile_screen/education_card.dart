import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/education_model.dart';
import '../../services/api_service.dart';
import '../../widgets/forms/edit_education_screen.dart';
import '../../widgets/common/proof_dialog.dart';

class EducationCard extends StatefulWidget {
  final EducationModel education;
  final VoidCallback? onTap;
  final bool? isInPortfolio;
  final VoidCallback? onVisibilityToggle;

  const EducationCard({
    super.key,
    required this.education,
    this.onTap,
    this.isInPortfolio,
    this.onVisibilityToggle,
  });

  @override
  State<EducationCard> createState() => _EducationCardState();
}

class _EducationCardState extends State<EducationCard> {
  late bool isVisible;

  @override
  void initState() {
    super.initState();
    isVisible = widget.education.isVisible;
  }

  @override
  void didUpdateWidget(EducationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.education.isVisible != oldWidget.education.isVisible) {
      isVisible = widget.education.isVisible;
    }
  }
// Update the build method in your EducationCard widget
// Replace the entire Widget build method with this:

  Widget build(BuildContext context) {
    // ignore: unused_local_variable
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
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // School Icon
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.transparent,
                          width: 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        size: 22,
                        color: Colors.white54,
                      ),
                    ),

                    const SizedBox(width: 14),

                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // School Name
                          Padding(
                            padding: const EdgeInsets.only(right: 60),
                            child: Text(
                              widget.education.school,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Degree & Field
                          if (widget.education.degree != null ||
                              widget.education.fieldOfStudy != null) ...[
                            Text(
                              [
                                widget.education.degree,
                                widget.education.fieldOfStudy
                              ]
                                  .where((e) => e != null && e.isNotEmpty)
                                  .join(' • '),
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],

                          // Verification Badge
                          if (widget.education.verificationStatus
                                      .toLowerCase() ==
                                  'approved' ||
                              widget.education.verificationStatus
                                      .toLowerCase() ==
                                  'verified')
                            GestureDetector(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => ProofDialog(
                                    itemId: widget.education.id,
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.1),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.verified_rounded,
                                      size: 10,
                                      color: Colors.white70,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'PROOF',
                                      style: GoogleFonts.inter(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white70,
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
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                widget.education.verificationStatus
                                    .toUpperCase(),
                                style: GoogleFonts.inter(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white54,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Action Icons (Column)
              Positioned(
                top: 12,
                right: 12,
                child: Column(
                  children: [
                    // Visibility Toggle
                    GestureDetector(
                      onTap: widget.onVisibilityToggle ??
                          () async {
                            setState(() => isVisible = !isVisible);
                            try {
                              await ApiService().updateEducation(
                                  widget.education.id,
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
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          (widget.isInPortfolio ?? isVisible)
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                          size: 16,
                          color: (widget.isInPortfolio ?? isVisible)
                              ? Colors.white
                              : Colors.white54,
                        ),
                      ),
                    ),

                    // Edit Button (Only if NOT verified/approved)
                    if (widget.education.verificationStatus.toLowerCase() !=
                            'approved' &&
                        widget.education.verificationStatus.toLowerCase() !=
                            'verified') ...[
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditEducationScreen(
                                  education: widget.education),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: Colors.white54,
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
  //         color: isActive ? Colors.white : Colors.white.withOpacity(0.7),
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
  //             padding: const EdgeInsets.all(12),
  //             child: Row(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 // School Logo Placeholder
  //                 Container(
  //                   width: 50,
  //                   height: 50,
  //                   decoration: BoxDecoration(
  //                     color: AppColors.lightGreen,
  //                     borderRadius: BorderRadius.circular(8),
  //                   ),
  //                   child: const Icon(Icons.school,
  //                       color: AppColors.primary, size: 24),
  //                 ),
  //                 const SizedBox(width: 12),
  //                 // Education Details
  //                 Expanded(
  //                   child: Column(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       Padding(
  //                         padding: const EdgeInsets.only(
  //                             right: 60), // Room for icons
  //                         child: Text(
  //                           widget.education.school,
  //                           style: const TextStyle(
  //                             fontSize: 16,
  //                             fontWeight: FontWeight.bold,
  //                           ),
  //                         ),
  //                       ),
  //                       const SizedBox(height: 4),
  //                       if (widget.education.degree != null ||
  //                           widget.education.fieldOfStudy != null) ...[
  //                         Text(
  //                           [
  //                             widget.education.degree,
  //                             widget.education.fieldOfStudy
  //                           ]
  //                               .where((e) => e != null && e.isNotEmpty)
  //                               .join(', '),
  //                           style: AppTextStyles.bodySmall.copyWith(
  //                             color: AppColors.textSecondary,
  //                             fontSize: 13,
  //                           ),
  //                         ),
  //                         const SizedBox(height: 4),
  //                       ],
  //                       const SizedBox(height: 4),
  //                       Container(
  //                         child: (widget.education.verificationStatus
  //                                         .toLowerCase() ==
  //                                     'approved' ||
  //                                 widget.education.verificationStatus
  //                                         .toLowerCase() ==
  //                                     'verified')
  //                             ? GestureDetector(
  //                                 onTap: () {
  //                                   showDialog(
  //                                     context: context,
  //                                     builder: (context) => ProofDialog(
  //                                       itemId: widget.education.id,
  //                                     ),
  //                                   );
  //                                 },
  //                                 child: Container(
  //                                   padding: const EdgeInsets.symmetric(
  //                                       horizontal: 8, vertical: 4),
  //                                   decoration: BoxDecoration(
  //                                     color: AppColors.lightGreen,
  //                                     borderRadius: BorderRadius.circular(4),
  //                                   ),
  //                                   child: Row(
  //                                     mainAxisSize: MainAxisSize.min,
  //                                     children: [
  //                                       Text(
  //                                         widget.education.verificationStatus
  //                                             .toUpperCase(),
  //                                         style: AppTextStyles.caption.copyWith(
  //                                           color: AppColors.primary,
  //                                           fontWeight: FontWeight.w600,
  //                                           fontSize: 10,
  //                                         ),
  //                                       ),
  //                                       const SizedBox(width: 4),
  //                                       const Icon(Icons.info_outline,
  //                                           size: 12, color: AppColors.primary),
  //                                     ],
  //                                   ),
  //                                 ),
  //                               )
  //                             : Container(
  //                                 padding: const EdgeInsets.symmetric(
  //                                     horizontal: 8, vertical: 4),
  //                                 decoration: BoxDecoration(
  //                                   color: Colors.grey[200],
  //                                   borderRadius: BorderRadius.circular(4),
  //                                 ),
  //                                 child: Text(
  //                                   widget.education.verificationStatus
  //                                       .toUpperCase(),
  //                                   style: AppTextStyles.caption.copyWith(
  //                                     color: Colors.grey[700],
  //                                     fontWeight: FontWeight.w600,
  //                                     fontSize: 10,
  //                                   ),
  //                                 ),
  //                               ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //
  //           // Top Right Icons
  //           Positioned(
  //             top: 8,
  //             right: 8,
  //             child: Row(
  //               children: [
  //                 IconButton(
  //                   padding: EdgeInsets.zero,
  //                   constraints: const BoxConstraints(),
  //                   onPressed: widget.onVisibilityToggle ??
  //                       () async {
  //                         setState(() => isVisible = !isVisible);
  //                         try {
  //                           await ApiService().updateEducation(
  //                               widget.education.id, {'isVisible': isVisible});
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
  //                 const SizedBox(width: 4),
  //                 IconButton(
  //                   padding: EdgeInsets.zero,
  //                   constraints: const BoxConstraints(),
  //                   onPressed: () {
  //                     Navigator.push(
  //                       context,
  //                       MaterialPageRoute(
  //                         builder: (_) =>
  //                             EditEducationScreen(education: widget.education),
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
