import 'package:flutter/material.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import 'create_org_screen.dart';
import '../../widgets/common/custom_app_bar.dart';

class CreatePageOptionsScreen extends StatelessWidget {
  const CreatePageOptionsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // Changed from Colors.black
      appBar: const CustomAppBar(
        title: '',
        showBackButton: true,
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Create Your Page', style: AppTextStyles.h1),
              const SizedBox(height: 8),
              Text(
                'Establish a verified presence for your organization.',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),
              _TypeCard(
                icon: Icons.school_rounded,
                title: 'Institution',
                subtitle: 'Universities, schools, and educational organizations',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const CreateOrgFormScreen(type: 'institution'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _TypeCard(
                icon: Icons.business_rounded,
                title: 'Company',
                subtitle: 'Businesses, startups, and professional organizations',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const CreateOrgFormScreen(type: 'company'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),
              _WhyCreateSection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _TypeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.darkBackground.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.textPrimary.withOpacity(0.1),
                      width: 1,
                    ),
                  ),
                  child: Icon(icon,color: AppColors.textPrimary, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.h3,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WhyCreateSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.darkBackground.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.textPrimary.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Why Create a Page?',
                style: AppTextStyles.h3,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _BenefitItem(
              'Build credibility with a verified professional profile'),
          const _BenefitItem(
              'Post updates, news, and job opportunities'),
          const _BenefitItem(
              'Connect with top talent and expand your network'),
        ],
      ),
    );
  }
}

class _BenefitItem extends StatelessWidget {
  final String text;
  const _BenefitItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 12,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// import 'package:flutter/material.dart';
// import '../../utils/colors.dart';
// import '../../utils/text_styles.dart';
// import 'create_org_screen.dart';
// import '../../widgets/common/custom_app_bar.dart';
//
// class CreatePageOptionsScreen extends StatelessWidget {
//   const CreatePageOptionsScreen({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: const CustomAppBar(
//         title: '',
//         showBackButton: true,
//       ),
//       body: SafeArea(
//         bottom: false,
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               Text('Create a Page', style: AppTextStyles.h1),
//               // Row(
//               //   crossAxisAlignment: CrossAxisAlignment.center,
//               //   children: [
//               //     Text('type',
//               //       style: AppTextStyles.h1.copyWith(
//               //         color: AppColors.accent,
//               //         fontStyle: FontStyle.italic,
//               //       ),
//               //     ),
//               //   ],
//               // ),
//               const SizedBox(height: 8),
//               Text(
//                 'Establish a verified presence for your organization.',
//                 style: AppTextStyles.bodyMedium
//                     .copyWith(color: AppColors.textSecondary),
//               ),
//               const SizedBox(height: 20),
//               _TypeCard(
//                 icon: Icons.school_rounded,
//                 title: 'Institution',
//                 subtitle: 'Schools, universities, and research centers issuing credentials.',
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) =>
//                       const CreateOrgFormScreen(type: 'institution'),
//                     ),
//                   );
//                 },
//               ),
//               const SizedBox(height: 15),
//               _TypeCard(
//                 icon: Icons.business_rounded,
//                 title: 'Company',
//                 subtitle: 'Businesses, non-profits, and startups connecting with talent.',
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) =>
//                       const CreateOrgFormScreen(type: 'company'),
//                     ),
//                   );
//                 },
//               ),
//               const SizedBox(height: 20),
//               _WhyCreateSection(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _TypeCard extends StatelessWidget {
//   final IconData icon;
//   final String title;
//   final String subtitle;
//   final VoidCallback onTap;
//
//   const _TypeCard({
//     required this.icon,
//     required this.title,
//     required this.subtitle,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.darkCard,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: AppColors.accent,
//           width: 2,
//         ),
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: onTap,
//           borderRadius: BorderRadius.circular(20),
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Row(
//               children: [
//                 Container(
//                   width: 60,
//                   height: 60,
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [
//                         AppColors.accent.withOpacity(0.3),
//                         AppColors.primary.withOpacity(0.3),
//                       ],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: Icon(icon, color: AppColors.accent, size: 32),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         title,
//                         style: AppTextStyles.h3.copyWith(
//                           color: Colors.white,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         subtitle,
//                         style: AppTextStyles.bodySmall.copyWith(
//                           color: AppColors.textSecondary,
//                           fontSize: 11,
//                           letterSpacing: 0.5,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.1),
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     Icons.arrow_forward_rounded,
//                     color: AppColors.accent,
//                     size: 20,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _WhyCreateSection extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: AppColors.darkCard,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: Colors.white.withOpacity(0.1),
//           width: 1,
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   color: AppColors.accent.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(
//                   Icons.info_outline_rounded,
//                   color: AppColors.accent,
//                   size: 24,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Text(
//                 'WHY CREATE A PAGE?',
//                 style: AppTextStyles.h3.copyWith(
//                   color: Colors.white,
//                   fontSize: 16,
//                   letterSpacing: 0.5,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),
//           const _BenefitItem(
//               'Build credibility with a verified professional profile for your org.'),
//           const _BenefitItem(
//               'Post updates, news, and job opportunities to followers.'),
//           const _BenefitItem(
//               'Expand your network and connect with top talent.'),
//         ],
//       ),
//     );
//   }
// }
//
// class _BenefitItem extends StatelessWidget {
//   final String text;
//   const _BenefitItem(this.text);
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             margin: const EdgeInsets.only(top: 2),
//             padding: const EdgeInsets.all(4),
//             decoration: BoxDecoration(
//               color: AppColors.accent.withOpacity(0.2),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.check_rounded,
//               color: AppColors.accent,
//               size: 14,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               text,
//               style: AppTextStyles.bodySmall.copyWith(
//                 color: AppColors.textSecondary,
//                 height: 1.5,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }




//-------------------------


// import 'package:flutter/material.dart';
// import '../../utils/colors.dart';
// import '../../utils/text_styles.dart';
// import 'create_org_screen.dart';
// import '../../widgets/common/custom_app_bar.dart';
//
// class CreatePageOptionsScreen extends StatelessWidget {
//   const CreatePageOptionsScreen({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: const CustomAppBar(
//         title: 'Create a Page',
//         showBackButton: true,
//       ),
//       body: SafeArea(
//         bottom: false,
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text('Choose your type', style: AppTextStyles.h2),
//               const SizedBox(height: 8),
//               Text(
//                 'Start building your professional presence.',
//                 style: AppTextStyles.bodyMedium
//                     .copyWith(color: AppColors.textSecondary),
//               ),
//               const SizedBox(height: 24),
//               _TypeCard(
//                 icon: Icons.school,
//                 title: 'Institution',
//                 subtitle: 'Schools, Universities,\nLearning Centers',
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) =>
//                           const CreateOrgFormScreen(type: 'institution'),
//                     ),
//                   );
//                 },
//               ),
//               const SizedBox(height: 16),
//               _TypeCard(
//                 icon: Icons.business,
//                 title: 'Company',
//                 subtitle: 'Businesses, Non-profits,\nStartups',
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) =>
//                           const CreateOrgFormScreen(type: 'company'),
//                     ),
//                   );
//                 },
//               ),
//               const SizedBox(height: 32),
//               _WhyCreateSection(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _TypeCard extends StatelessWidget {
//   final IconData icon;
//   final String title;
//   final String subtitle;
//   final VoidCallback onTap;
//
//   const _TypeCard({
//     required this.icon,
//     required this.title,
//     required this.subtitle,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(20),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: AppColors.primary, width: 2),
//         ),
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: AppColors.lightGreen,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Icon(icon, color: AppColors.primary, size: 32),
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(title, style: AppTextStyles.h3),
//                   const SizedBox(height: 4),
//                   Text(
//                     subtitle,
//                     style: AppTextStyles.bodySmall
//                         .copyWith(color: AppColors.textSecondary),
//                   ),
//                 ],
//               ),
//             ),
//             const Icon(Icons.chevron_right, color: AppColors.iconGray),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _WhyCreateSection extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               const Icon(Icons.help_outline,
//                   color: AppColors.primary, size: 24),
//               const SizedBox(width: 12),
//               Text('Why create a page?', style: AppTextStyles.h3),
//             ],
//           ),
//           const SizedBox(height: 16),
//           const _BenefitItem(
//               'Build credibility with a verified professional profile for your organization'),
//           const _BenefitItem(
//               'Post updates, news, and job opportunities to your followers'),
//           const _BenefitItem(
//               'Expand your network and connect with top talent in your industry'),
//         ],
//       ),
//     );
//   }
// }
//
// class _BenefitItem extends StatelessWidget {
//   final String text;
//   const _BenefitItem(this.text);
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Icon(Icons.check_circle, color: AppColors.success, size: 20),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               text,
//               style: AppTextStyles.bodySmall
//                   .copyWith(color: AppColors.textSecondary),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
