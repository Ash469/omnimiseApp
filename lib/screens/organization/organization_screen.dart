import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/organization_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/animation_constants.dart';
import '../network/search_screen.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/animations/animation_widgets.dart';
import '../../widgets/loading/shimmer_loading.dart';
import 'create_page_options_screen.dart';
import 'organization_profile_screen.dart';
import '../../widgets/common/app_drawer.dart';
import 'package:cached_network_image/cached_network_image.dart';

class OrganizationScreen extends ConsumerStatefulWidget {
  const OrganizationScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<OrganizationScreen> createState() => _OrganizationScreenState();
}

class _OrganizationScreenState extends ConsumerState<OrganizationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fabController;
  late Animation<double> _fabScaleAnimation;
  late Animation<double> _fabRotationAnimation;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      duration: AnimationConstants.medium,
      vsync: this,
    );

    _fabScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fabController,
      curve: AnimationConstants.bounceIn,
    ));

    _fabRotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fabController,
      curve: AnimationConstants.smoothEase,
    ));

    // Delay FAB entrance
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _fabController.forward();
    });
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final myOrgsAsync = ref.watch(myOrganizationsProvider);
    const isDark = true;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: const CustomAppBar(
        title: 'MY PAGES',
        showBackButton: false,
        showDrawer: true,
      ),
      drawer: const AppDrawer(),
      body: SafeArea(
        bottom: false,
        child: myOrgsAsync.when(
          data: (orgs) {
            if (orgs.isEmpty) {
              return _EmptyState();
            }
            return RefreshIndicator(
              onRefresh: () async => ref.refresh(myOrganizationsProvider),
              color: AppColors.primary,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: orgs.length,
                itemBuilder: (context, index) {
                  return FadeSlideAnimation(
                    delay: AnimationConstants.staggerShort * index,
                    duration: AnimationConstants.normal,
                    curve: AnimationConstants.smoothEase,
                    child: _OrgListTile(org: orgs[index]),
                  );
                },
              ),
            );
          },
          loading: () => ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            itemCount: 5,
            itemBuilder: (context, index) {
              return Shimmer(
                child: OrganizationCardSkeleton(),
              );
            },
          ),
          error: (err, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline,
                    size: 64, color: AppColors.error.withOpacity(0.5)),
                const SizedBox(height: 16),
                Text(
                  'Error: $err',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabScaleAnimation,
        child: RotationTransition(
          turns: _fabRotationAnimation,
          child: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CreatePageOptionsScreen()),
              );
            },
            backgroundColor: AppColors.accent,
            elevation: 8,
            child: const Icon(
              Icons.add,
              size: 28,
              color: isDark ? AppColors.darkBackground : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrgListTile extends StatefulWidget {
  final dynamic org; // Expecting OrganizationModel
  const _OrgListTile({required this.org});

  @override
  State<_OrgListTile> createState() => _OrgListTileState();
}

class _OrgListTileState extends State<_OrgListTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AnimationConstants.fast,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: AnimationConstants.scalePressed,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: AnimationConstants.quickBounce,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _controller.reverse();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrganizationProfileScreen(orgId: widget.org.id),
      ),
    );
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    const isDark = true;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkBackground : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isPressed
                  ? AppColors.textPrimary
                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
              width: 1.5,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Hero(
              tag: 'org_logo_${widget.org.id}',
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkBackground
                      : AppColors.lightBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    width: 1,
                  ),
                ),
                child: widget.org.logo != null && widget.org.logo.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: widget.org.logo!,
                          fit: BoxFit.cover,
                          errorWidget: (context, error, stackTrace) {
                            return const Icon(
                              Icons.business,
                              color: isDark
                                  ? AppColors.textPrimary
                                  : AppColors.lightTextSecondary,
                              size: 28,
                            );
                          },
                          placeholder: (_, __) =>
                              Container(color: Colors.white10),
                        ),
                      )
                    : const Icon(
                        Icons.business,
                        color: isDark
                            ? AppColors.textPrimary
                            : AppColors.lightTextSecondary,
                        size: 28,
                      ),
              ),
            ),
            title: Text(
              widget.org.name,
              style: AppTextStyles.h3.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkText : AppColors.lightText,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '@${widget.org.slug}',
                style: AppTextStyles.bodySmall.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ),
            trailing: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.textPrimary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.textPrimary,
                size: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const isDark = true;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BounceAnimation(
            delay: const Duration(milliseconds: 200),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.layers_clear_outlined,
                size: 80,
                color: AppColors.primary.withOpacity(0.5),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FadeSlideAnimation(
            delay: const Duration(milliseconds: 400),
            child: Text(
              'No Organizations Yet',
              style: AppTextStyles.h2.copyWith(
                color: isDark ? AppColors.darkText : AppColors.lightText,
              ),
            ),
          ),
          const SizedBox(height: 12),
          FadeSlideAnimation(
            delay: const Duration(milliseconds: 500),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Create your first organization page to start managing your professional presence.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          BounceAnimation(
            delay: const Duration(milliseconds: 600),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const CreatePageOptionsScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_circle_outline,
                      size: 20, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    'Create a Page',
                    style: AppTextStyles.button.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../providers/organization_provider.dart';
// import '../../utils/colors.dart';
// import '../../utils/text_styles.dart';
// import '../../utils/animation_constants.dart';
// import '../network/search_screen.dart';
// import '../../widgets/common/custom_app_bar.dart';
// import '../../widgets/animations/animation_widgets.dart';
// import '../../widgets/loading/shimmer_loading.dart';
// import 'create_page_options_screen.dart';
// import 'organization_profile_screen.dart';
// import '../../widgets/common/app_drawer.dart';
//
// class OrganizationScreen extends ConsumerStatefulWidget {
//   const OrganizationScreen({Key? key}) : super(key: key);
//
//   @override
//   ConsumerState<OrganizationScreen> createState() => _OrganizationScreenState();
// }
//
// class _OrganizationScreenState extends ConsumerState<OrganizationScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _fabController;
//   late Animation<double> _fabScaleAnimation;
//   late Animation<double> _fabRotationAnimation;
//
//   @override
//   void initState() {
//     super.initState();
//     _fabController = AnimationController(
//       duration: AnimationConstants.medium,
//       vsync: this,
//     );
//
//     _fabScaleAnimation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _fabController,
//       curve: AnimationConstants.bounceIn,
//     ));
//
//     _fabRotationAnimation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _fabController,
//       curve: AnimationConstants.smoothEase,
//     ));
//
//     // Delay FAB entrance
//     Future.delayed(const Duration(milliseconds: 400), () {
//       if (mounted) _fabController.forward();
//     });
//   }
//
//   @override
//   void dispose() {
//     _fabController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final myOrgsAsync = ref.watch(myOrganizationsProvider);
//
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: const CustomAppBar(
//         title: 'MY PAGES',
//         showBackButton: false,
//         showDrawer: true,
//       ),
//       drawer: const AppDrawer(),
//       body: SafeArea(
//         bottom: false,
//         child: Stack(
//           children: [
//             // Decorative blob shapes in background
//             Positioned(
//               top: -100,
//               right: -100,
//               child: Container(
//                 width: 300,
//                 height: 300,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: RadialGradient(
//                     colors: [
//                       AppColors.primary.withOpacity(0.05),
//                       AppColors.primary.withOpacity(0.0),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               bottom: -150,
//               left: -150,
//               child: Container(
//                 width: 400,
//                 height: 400,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: RadialGradient(
//                     colors: [
//                       AppColors.accent.withOpacity(0.05),
//                       AppColors.accent.withOpacity(0.0),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             // Main content
//             myOrgsAsync.when(
//               data: (orgs) {
//                 if (orgs.isEmpty) {
//                   return _EmptyState();
//                 }
//                 return RefreshIndicator(
//                   onRefresh: () async => ref.refresh(myOrganizationsProvider),
//                   color: AppColors.primary,
//                   child: ListView.builder(
//                     padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
//                     itemCount: orgs.length,
//                     itemBuilder: (context, index) {
//                       return FadeSlideAnimation(
//                         delay: AnimationConstants.staggerShort * index,
//                         duration: AnimationConstants.normal,
//                         curve: AnimationConstants.smoothEase,
//                         child: _OrgListTile(org: orgs[index]),
//                       );
//                     },
//                   ),
//                 );
//               },
//               loading: () => ListView.builder(
//                 padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
//                 itemCount: 5,
//                 itemBuilder: (context, index) {
//                   return Shimmer(
//                     child: OrganizationCardSkeleton(),
//                   );
//                 },
//               ),
//               error: (err, stack) => Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Icons.error_outline,
//                         size: 64, color: AppColors.error.withOpacity(0.5)),
//                     const SizedBox(height: 16),
//                     Text('Error: $err', style: AppTextStyles.bodyMedium),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: ScaleTransition(
//         scale: _fabScaleAnimation,
//         child: RotationTransition(
//           turns: _fabRotationAnimation,
//           child: FloatingActionButton.extended(
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                     builder: (_) => const CreatePageOptionsScreen()),
//               );
//             },
//             backgroundColor: AppColors.accent,
//             elevation: 8,
//             icon: const Icon(Icons.add, size: 24),
//             label: Text(
//               'Create',
//               style: AppTextStyles.button.copyWith(fontSize: 16),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _OrgListTile extends StatefulWidget {
//   final dynamic org; // Expecting OrganizationModel
//   const _OrgListTile({required this.org});
//
//   @override
//   State<_OrgListTile> createState() => _OrgListTileState();
// }
//
// class _OrgListTileState extends State<_OrgListTile>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<double> _scaleAnimation;
//   late Animation<double> _shadowAnimation;
//   bool _isPressed = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       duration: AnimationConstants.fast,
//       vsync: this,
//     );
//
//     _scaleAnimation = Tween<double>(
//       begin: 1.0,
//       end: AnimationConstants.scalePressed,
//     ).animate(CurvedAnimation(
//       parent: _controller,
//       curve: AnimationConstants.quickBounce,
//     ));
//
//     _shadowAnimation = Tween<double>(
//       begin: 10.0,
//       end: 4.0,
//     ).animate(CurvedAnimation(
//       parent: _controller,
//       curve: AnimationConstants.quickBounce,
//     ));
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   void _handleTapDown(TapDownDetails details) {
//     setState(() => _isPressed = true);
//     _controller.forward();
//   }
//
//   void _handleTapUp(TapUpDetails details) {
//     setState(() => _isPressed = false);
//     _controller.reverse();
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => OrganizationProfileScreen(orgId: widget.org.id),
//       ),
//     );
//   }
//
//   void _handleTapCancel() {
//     setState(() => _isPressed = false);
//     _controller.reverse();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTapDown: _handleTapDown,
//       onTapUp: _handleTapUp,
//       onTapCancel: _handleTapCancel,
//       child: ScaleTransition(
//         scale: _scaleAnimation,
//         child: AnimatedBuilder(
//           animation: _shadowAnimation,
//           builder: (context, child) {
//             return Container(
//               margin: const EdgeInsets.only(bottom: 16),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [
//                     Colors.white,
//                     AppColors.cardGradientOverlay[1],
//                   ],
//                 ),
//                 borderRadius: BorderRadius.circular(24),
//                 border: Border.all(
//                   color: _isPressed
//                       ? AppColors.primary.withOpacity(0.3)
//                       : Colors.transparent,
//                   width: 2,
//                 ),
//                 boxShadow: [
//                   BoxShadow(
//                     color: AppColors.primary.withOpacity(0.08),
//                     blurRadius: _shadowAnimation.value,
//                     offset: Offset(0, _shadowAnimation.value / 2),
//                     spreadRadius: _isPressed ? 2 : 0,
//                   ),
//                 ],
//               ),
//               child: child,
//             );
//           },
//           child: ListTile(
//             contentPadding: const EdgeInsets.all(16),
//             leading: Hero(
//               tag: 'org_logo_${widget.org.id}',
//               child: Container(
//                 width: 60,
//                 height: 60,
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: AppColors.animatedGradient1,
//                   ),
//                   borderRadius: BorderRadius.circular(16),
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppColors.primary.withOpacity(0.2),
//                       blurRadius: 8,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: widget.org.logo != null && widget.org.logo.isNotEmpty
//                     ? ClipRRect(
//                         borderRadius: BorderRadius.circular(16),
//                         child: Image.network(
//                           widget.org.logo,
//                           fit: BoxFit.cover,
//                           errorBuilder: (context, error, stackTrace) {
//                             return const Icon(Icons.business,
//                                 color: Colors.white, size: 30);
//                           },
//                         ),
//                       )
//                     : const Icon(Icons.business, color: Colors.white, size: 30),
//               ),
//             ),
//             title: Text(
//               widget.org.name,
//               style: AppTextStyles.h3.copyWith(
//                 fontWeight: FontWeight.w700,
//                 letterSpacing: -0.5,
//               ),
//             ),
//             subtitle: Text(
//               '@${widget.org.slug}',
//               style: AppTextStyles.bodySmall.copyWith(
//                 color: AppColors.textSecondary,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             trailing: Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: AppColors.primary.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Icon(
//                 Icons.arrow_forward_ios_rounded,
//                 color: AppColors.primary,
//                 size: 18,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _EmptyState extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           BounceAnimation(
//             delay: const Duration(milliseconds: 200),
//             child: Container(
//               padding: const EdgeInsets.all(32),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [
//                     AppColors.primary.withOpacity(0.1),
//                     AppColors.accent.withOpacity(0.1),
//                   ],
//                 ),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.layers_clear_outlined,
//                 size: 80,
//                 color: AppColors.primary.withOpacity(0.5),
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),
//           FadeSlideAnimation(
//             delay: const Duration(milliseconds: 400),
//             child: Text('No Organizations Yet', style: AppTextStyles.h2),
//           ),
//           const SizedBox(height: 12),
//           FadeSlideAnimation(
//             delay: const Duration(milliseconds: 500),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 40),
//               child: Text(
//                 'Create your first organization page to start managing your professional presence.',
//                 textAlign: TextAlign.center,
//                 style: AppTextStyles.bodyMedium
//                     .copyWith(color: AppColors.textSecondary),
//               ),
//             ),
//           ),
//           const SizedBox(height: 32),
//           BounceAnimation(
//             delay: const Duration(milliseconds: 600),
//             child: ElevatedButton(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                       builder: (_) => const CreatePageOptionsScreen()),
//                 );
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primary,
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 elevation: 4,
//                 shadowColor: AppColors.primary.withOpacity(0.4),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Icon(Icons.add_circle_outline, size: 20),
//                   const SizedBox(width: 8),
//                   Text('Create a Page', style: AppTextStyles.button),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
