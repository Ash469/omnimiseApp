import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omnimise/screens/profile_screen.dart';
import 'package:omnimise/screens/my_portfolio_screen.dart';
import 'package:omnimise/screens/public_portfolio_screen.dart';
import 'dart:async';
import 'package:omnimise/screens/verification_screen.dart';
import 'package:omnimise/screens/organization_screen.dart';
import '../utils/colors.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import '../providers/service_providers.dart';
import '../providers/theme_provider.dart';
import '../widgets/custom_app_bar.dart';
import 'public_org_profile_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _currentIndex = 1;
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  bool _isLoading = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _performSearch(String query) async {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    setState(() {
      _isSearching = query.isNotEmpty;
    });

    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isLoading = false;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      setState(() {
        _isLoading = true;
      });

      try {
        final results = await ref.read(apiServiceProvider).globalSearch(query);
        setState(() {
          _searchResults = results;
          _isLoading = false;
        });
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        print('Search Error: $e');
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeProvider);
    final bgColor = isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE8EBF0);
    final cardColor = isDark ? const Color(0xFF3A3A3C) : const Color(0xFFF3F4F6);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: CustomAppBar(
        title: 'Search',
        showBackButton: false,
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: Colors.white,
              size: 22,
            ),
            onPressed: () {
              ref.read(themeProvider.notifier).state = !isDark;
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            _buildSearchBar(isDark, cardColor),
            const SizedBox(height: 20),
            _buildResultsCount(isDark),
            Expanded(child: _buildSearchResults(isDark)),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == _currentIndex) return;

          setState(() => _currentIndex = index);

          switch (index) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const MyPortfolioScreen(),
                ),
              );
              break;

            case 1:
            // Already on SearchScreen
              break;

            case 2:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const VerificationScreen(),
                ),
              );
              break;

            case 3:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
              break;

            case 4:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const OrganizationScreen(),
                ),
              );
              break;
          }
        },
      ),
    );
  }

  Widget _buildSearchBar(bool isDark, Color cardColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Neumorphic(
        style: NeumorphicStyle(
          depth: isDark ? -4 : -8,
          intensity: isDark ? 0.6 : 0.9,
          surfaceIntensity: 0.25,
          color: cardColor,
          boxShape: NeumorphicBoxShape.roundRect(
            BorderRadius.circular(18),
          ),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: _performSearch,
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.grey.shade200 : Colors.grey.shade900,
          ),
          decoration: InputDecoration(
            hintText: 'Search people, orgs...',
            hintStyle: GoogleFonts.inter(
              fontSize: 14,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade700,
            ),
            suffixIcon: _isSearching
                ? IconButton(
              icon: Icon(
                Icons.close_rounded,
                color: isDark ? Colors.grey.shade500 : Colors.grey.shade700,
              ),
              onPressed: () {
                _searchController.clear();
                _performSearch('');
              },
            )
                : Icon(
              Icons.trending_up_rounded,
              color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
            ),
            border: InputBorder.none,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          ),
        ),
      ),
    );
  }

  Widget _buildResultsCount(bool isDark) {
    if (_isLoading) return const SizedBox.shrink();
    if (!_isSearching) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '${_searchResults.length} RESULTS FOUND',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.grey.shade500 : AppColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults(bool isDark) {
    if (_isLoading) {
      return const Center(
        child: NeumorphicProgressIndeterminate(),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Neumorphic(
              style: NeumorphicStyle(
                depth: isDark ? -4 : -8,
                intensity: isDark ? 0.5 : 0.7,
                surfaceIntensity: 0.2,
                boxShape: const NeumorphicBoxShape.circle(),
                color: isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE8EBF0),
              ),
              padding: const EdgeInsets.all(32),
              child: Icon(
                _isSearching ? Icons.search_off_rounded : Icons.search_rounded,
                size: 64,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _isSearching ? 'No matches yet' : 'Try searching creators or orgs',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isSearching
                  ? 'Check your spelling or try different keywords'
                  : 'Discover professionals and organizations',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      itemCount: _searchResults.length,
      separatorBuilder: (context, index) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final result = _searchResults[index];
        return _buildResultCard(result, isDark);
      },
    );
  }

  Widget _buildResultCard(Map<String, dynamic> result, bool isDark) {
    final type = result['type'] ?? 'user';
    final name = (result['name'] ?? 'Unknown').toString();
    final subtext = (result['subtext'] ?? '').toString();
    final imageUrl = result['image']?.toString();
    final id = (result['_id'] ?? result['id']).toString();
    final username = (result['username'] ?? '').toString();

    final image = (imageUrl != null && imageUrl.isNotEmpty)
        ? imageUrl
        : 'https://i.pravatar.cc/100?img=${(id.hashCode).abs() % 70}';

    final cardColor = isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE8EBF0);
    final textColor = isDark ? Colors.grey.shade100 : Colors.grey.shade900;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return GestureDetector(
      onTap: () {
        if (type == 'organization') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PublicOrgProfileScreen(orgId: id),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PublicPortfolioScreen(
                username: username.isNotEmpty ? username : id,
                initialIndex: 1,
              ),
            ),
          );
        }
      },
      child: Neumorphic(
        style: NeumorphicStyle(
          depth: isDark ? 4 : 6,
          intensity: isDark ? 0.5 : 0.7,
          surfaceIntensity: 0.2,
          boxShape: NeumorphicBoxShape.roundRect(
            BorderRadius.circular(18),
          ),
          color: cardColor,
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Neumorphic(
                style: NeumorphicStyle(
                  depth: isDark ? 3 : 5,
                  intensity: isDark ? 0.5 : 0.65,
                  surfaceIntensity: 0.15,
                  color: cardColor,
                  boxShape: const NeumorphicBoxShape.circle(),
                ),
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.transparent,
                  backgroundImage: NetworkImage(image),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                        ),
                        if (type == 'organization') ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.verified_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtext,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: subtextColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
              ),
            ],
          ),
        ),
      ),
    );
  }
}







// import 'package:flutter/material.dart';
// import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:omnimise/screens/profile_screen.dart';
// import 'package:omnimise/screens/my_portfolio_screen.dart';
// import 'package:omnimise/screens/public_portfolio_screen.dart';
// import 'dart:async';
// import 'package:omnimise/screens/verification_screen.dart';
// import 'package:omnimise/screens/organization_screen.dart';
// import '../utils/colors.dart';
// import '../widgets/custom_bottom_nav_bar.dart';
// import '../providers/service_providers.dart';
// import 'package:omnimise/widgets/custom_app_bar.dart';
// import 'public_org_profile_screen.dart';
//
// class SearchScreen extends ConsumerStatefulWidget {
//   const SearchScreen({Key? key}) : super(key: key);
//
//   @override
//   ConsumerState<SearchScreen> createState() => _SearchScreenState();
// }
//
// class _SearchScreenState extends ConsumerState<SearchScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   int _currentIndex = 1; // Search tab index
//   List<Map<String, dynamic>> _searchResults = [];
//   bool _isSearching = false;
//   bool _isLoading = false;
//   Timer? _debounce;
//
//   @override
//   void initState() {
//     super.initState();
//   }
//
//   Future<void> _performSearch(String query) async {
//     if (_debounce?.isActive ?? false) _debounce!.cancel();
//
//     setState(() {
//       _isSearching = query.isNotEmpty;
//     });
//
//     if (query.isEmpty) {
//       setState(() {
//         _searchResults = [];
//         _isLoading = false;
//       });
//       return;
//     }
//
//     _debounce = Timer(const Duration(milliseconds: 500), () async {
//       setState(() {
//         _isLoading = true;
//       });
//
//       try {
//         final results = await ref.read(apiServiceProvider).globalSearch(query);
//         setState(() {
//           _searchResults = results;
//           _isLoading = false;
//         });
//       } catch (e) {
//         setState(() {
//           _isLoading = false;
//         });
//         print('Search Error: $e');
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       body: SafeArea(
//         child: Column(
//           children: [
//             buildCurvedHeader('Search'),
//             buildWhiteBody(
//               Column(
//                 children: [
//                   _buildSearchBar(),
//                   const SizedBox(height: 16),
//                   _buildResultsCount(),
//                   Expanded(child: _buildSearchResults()),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//       bottomNavigationBar: CustomBottomNavBar(
//         currentIndex: _currentIndex,
//         onTap: (index) {
//           if (index == _currentIndex) return;
//
//           setState(() => _currentIndex = index);
//
//           switch (index) {
//             case 0:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => const MyPortfolioScreen(),
//                 ),
//               );
//               break;
//
//             case 1:
//               // Already on SearchScreen
//               break;
//
//             case 2:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => const VerificationScreen(),
//                 ),
//               );
//               break;
//
//             case 3:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => const ProfileScreen(),
//                 ),
//               );
//               break;
//
//             case 4:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => const OrganizationScreen(),
//                 ),
//               );
//               break;
//           }
//         },
//       ),
//     );
//   }
//
//   // Removed _buildHeader as it's replaced by CustomAppBar
//
//   Widget _buildSearchBar() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
//       child: Neumorphic(
//         style: NeumorphicStyle(
//           depth: -8,
//           intensity: 0.9,
//           surfaceIntensity: 0.25,
//           color: const Color(0xFFF3F4F6), // soft gray
//           boxShape: NeumorphicBoxShape.roundRect(
//             BorderRadius.circular(18),
//           ),
//         ),
//         child: TextField(
//           controller: _searchController,
//           onChanged: _performSearch,
//           style: GoogleFonts.inter(
//             fontSize: 15,
//             fontWeight: FontWeight.w500,
//           ),
//           decoration: InputDecoration(
//             hintText: 'Search people, orgs',
//             hintStyle: GoogleFonts.inter(
//               fontSize: 14,
//               color: Colors.grey.shade600,
//             ),
//             prefixIcon: const Icon(Icons.search_rounded),
//             suffixIcon: _isSearching
//                 ? IconButton(
//               icon: const Icon(Icons.close_rounded),
//               onPressed: () {
//                 _searchController.clear();
//                 _performSearch('');
//               },
//             )
//                 : const Icon(Icons.trending_up_rounded),
//             border: InputBorder.none,
//             contentPadding:
//             const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
//           ),
//         ),
//       ),
//     );
//   }
//
//
//
//   Widget _buildResultsCount() {
//     if (_isLoading) return const SizedBox.shrink();
//     if (!_isSearching) return const SizedBox.shrink();
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Align(
//         alignment: Alignment.centerLeft,
//         child: Text(
//           '${_searchResults.length} RESULTS FOUND',
//           style: GoogleFonts.inter(
//             fontSize: 12,
//             fontWeight: FontWeight.w700,
//             color: AppColors.textSecondary,
//             letterSpacing: 0.5,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSearchResults() {
//     if (_isLoading) {
//       return const Center(
//         child: NeumorphicProgressIndeterminate(),
//       );
//     }
//
//     if (_searchResults.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               _isSearching ? Icons.search_off : Icons.search,
//               size: 64,
//               color: AppColors.textTertiary,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               _isSearching ? 'No matches yet' : 'Try searching creators or orgs',
//               style: GoogleFonts.inter(
//                 fontSize: 15,
//                 fontWeight: FontWeight.w500,
//                 color: AppColors.textSecondary,
//               ),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return ListView.separated(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       itemCount: _searchResults.length,
//       separatorBuilder: (context, index) => const SizedBox(height: 12),
//       itemBuilder: (context, index) {
//         final result = _searchResults[index];
//         return _buildResultCard(result);
//       },
//     );
//   }
//
//   Widget _buildResultCard(Map<String, dynamic> result) {
//     final type = result['type'] ?? 'user';
//     final name = (result['name'] ?? 'Unknown').toString();
//     final subtext = (result['subtext'] ?? '').toString();
//     final imageUrl = result['image']?.toString();
//     final id = (result['_id'] ?? result['id']).toString();
//     final username = (result['username'] ?? '').toString();
//
//     final image = (imageUrl != null && imageUrl.isNotEmpty)
//         ? imageUrl
//         : 'https://i.pravatar.cc/100?img=${(id.hashCode).abs() % 70}';
//
//     return GestureDetector(
//       onTap: () {
//         if (type == 'organization') {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => PublicOrgProfileScreen(orgId: id),
//             ),
//           );
//         } else {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => PublicPortfolioScreen(
//                 username: username.isNotEmpty ? username : id,
//                 initialIndex: 1,
//               ),
//             ),
//           );
//         }
//       },
//       child: Neumorphic(
//         margin: const EdgeInsets.only(bottom: 12),
//         style: NeumorphicStyle(
//           depth: 6,
//           intensity: 0.7,
//           surfaceIntensity: 0.2,
//           boxShape: NeumorphicBoxShape.roundRect(
//             BorderRadius.circular(16),
//           ),
//           color: Colors.grey.shade100,
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Row(
//             children: [
//               Neumorphic(
//                 style: NeumorphicStyle(
//                   depth: 8,
//                   intensity: 0.65,
//                   surfaceIntensity: 0.15,
//                   color: const Color(0xFFF6F7F9),
//                   boxShape: NeumorphicBoxShape.roundRect(
//                     BorderRadius.circular(18),
//                   ),
//                 ),
//                 child: CircleAvatar(
//                   radius: 24,
//                   backgroundImage: NetworkImage(image),
//                 ),
//               ),
//               const SizedBox(width: 14),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Text(
//                           name,
//                           style: GoogleFonts.inter(
//                             fontSize: 15,
//                             fontWeight: FontWeight.w600,
//                             color: AppColors.textPrimary,
//                           ),
//                         ),
//                         if (type == 'organization') ...[
//                           const SizedBox(width: 6),
//                           const Icon(
//                             Icons.verified,
//                             size: 14,
//                             color: AppColors.primary,
//                           ),
//                         ],
//                       ],
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       subtext,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: GoogleFonts.inter(
//                         fontSize: 12,
//                         color: AppColors.textSecondary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const Icon(
//                 Icons.arrow_forward_ios_rounded,
//                 size: 14,
//                 color: Colors.grey,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//   Widget buildWhiteBody(Widget child) {
//     return Expanded(
//       child: Container(
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(28),
//             topRight: Radius.circular(28),
//           ),
//         ),
//         child: child,
//       ),
//     );
//   }
//
//   Widget buildCurvedHeader(String title) {
//     return SizedBox(
//       height: 170,
//       child: Stack(
//         children: [
//           /// Yellow background with curve
//           ClipPath(
//             clipper: BottomCurveClipper(),
//             child: Container(
//               height: 140,
//               width: double.infinity,
//               color: Colors.amber, // your yellow
//             ),
//           ),
//
//           /// Screen title
//           Positioned(
//             top: 50,
//             left: 0,
//             right: 0,
//             child: Center(
//               child: Text(
//                 title,
//                 style: GoogleFonts.inter(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.black,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// class BottomCurveClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     final path = Path();
//
//     path.lineTo(0, size.height - 40);
//
//     path.quadraticBezierTo(
//       size.width / 2,
//       size.height + 40,
//       size.width,
//       size.height - 40,
//     );
//
//     path.lineTo(size.width, 0);
//     path.close();
//
//     return path;
//   }
//
//
//   @override
//   bool shouldReclip(CustomClipper<Path> oldClipper) => false;
// }
//
