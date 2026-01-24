import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/education_model.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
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
    final bool isActive = widget.isInPortfolio ?? isVisible;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        // decoration: BoxDecoration(
        //   gradient: isActive
        //       ? LinearGradient(
        //           colors: [
        //             const Color(0xFFF3E5F5),
        //             const Color(0xFFE1BEE7),
        //           ],
        //           begin: Alignment.topLeft,
        //           end: Alignment.bottomRight,
        //         )
        //       : null,
        //   color: isActive ? null : Colors.white.withOpacity(0.5),
        //   borderRadius: BorderRadius.circular(20),
        //   border: Border.all(
        //     color: isActive
        //         ? const Color(0xFF9D50BB)
        //         : Colors.grey.withOpacity(0.2),
        //     width: isActive ? 2 : 1,
        //   ),
        //   boxShadow: isActive
        //       ? [
        //           BoxShadow(
        //             color: const Color(0xFF9D50BB).withOpacity(0.2),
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
              ?  const Color(0xFF1A1A2E)
              : const Color(0xFF1A1A2E).withOpacity(0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? AppColors.primary : Colors.grey.withOpacity(0.2),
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
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // School Icon
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.primary.withOpacity(0.15)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isActive ? AppColors.primary : Colors.grey.shade300,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.school_rounded,
                        size: 24,
                        color: isActive ? AppColors.primary : Colors.grey.shade600,
                      ),
                    ),

                    // Container(
                    //   width: 56,
                    //   height: 56,
                    //   decoration: BoxDecoration(
                    //     gradient: LinearGradient(
                    //       colors: isActive
                    //           ? [
                    //               const Color(0xFF9D50BB),
                    //               const Color(0xFF6E48AA),
                    //             ]
                    //           : [
                    //               Colors.grey.shade200,
                    //               Colors.grey.shade300,
                    //             ],
                    //       begin: Alignment.topLeft,
                    //       end: Alignment.bottomRight,
                    //     ),
                    //     borderRadius: BorderRadius.circular(16),
                    //     boxShadow: isActive
                    //         ? [
                    //             BoxShadow(
                    //               color:
                    //                   const Color(0xFF9D50BB).withOpacity(0.3),
                    //               blurRadius: 12,
                    //               offset: const Offset(0, 4),
                    //             ),
                    //           ]
                    //         : [],
                    //   ),
                    //   child: ClipRRect(
                    //     borderRadius: BorderRadius.circular(16),
                    //     child: (widget.education.media.isNotEmpty ||
                    //             widget.education.logo != null)
                    //         ? Image.network(
                    //             widget.education.media.isNotEmpty
                    //                 ? widget.education.media[0]
                    //                 : widget.education.logo!,
                    //             fit: BoxFit.cover,
                    //             errorBuilder: (context, error, stackTrace) =>
                    //                 Icon(
                    //               Icons.school_rounded,
                    //               size: 28,
                    //               color: isActive
                    //                   ? Colors.white
                    //                   : Colors.grey.shade600,
                    //             ),
                    //           )
                    //         : Icon(
                    //             Icons.school_rounded,
                    //             size: 28,
                    //             color: isActive
                    //                 ? Colors.white
                    //                 : Colors.grey.shade600,
                    //           ),
                    //   ),
                    // ),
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
                                color: isActive
                                    ? const Color(0xFF1A1A1A)
                                    : Colors.grey.shade800,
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
                                color: Colors.grey.shade700,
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
                              // child: Container(
                              //   padding: const EdgeInsets.symmetric(
                              //       horizontal: 10, vertical: 5),
                              //   decoration: BoxDecoration(
                              //     gradient: const LinearGradient(
                              //       colors: [
                              //         Color(0xFF9D50BB),
                              //         Color(0xFF6E48AA),
                              //       ],
                              //     ),
                              //     borderRadius: BorderRadius.circular(20),
                              //     boxShadow: [
                              //       BoxShadow(
                              //         color: const Color(0xFF9D50BB)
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
                                    const Icon(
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
                                widget.education.verificationStatus
                                    .toUpperCase(),
                                style: GoogleFonts.inter(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey.shade600,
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
                          color: (widget.isInPortfolio ?? isVisible)
                              ? const Color(0xFF9D50BB).withOpacity(0.2)
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          (widget.isInPortfolio ?? isVisible)
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                          size: 18,
                          color: (widget.isInPortfolio ?? isVisible)
                              ? const Color(0xFF9D50BB)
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
                            builder: (_) => EditEducationScreen(
                                education: widget.education),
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
