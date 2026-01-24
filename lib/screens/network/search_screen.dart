
import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omnimise/screens/portfolio/public_portfolio_screen.dart';
import 'dart:async';
import '../../utils/colors.dart';
import '../../providers/service_providers.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../organization/public_org_profile_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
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
    final bgColor = isDark ? const Color(0xFF0A0F1C) : const Color(0xFFF5F5F5);
    final cardColor = isDark ? const Color(0xFF1A1A2E) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(
        title: 'SEARCH',
        showBackButton: false,
        showDrawer: true,
      ),
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(isDark, cardColor),
            const SizedBox(height: 20),
            _buildResultsCount(isDark),
            const SizedBox(height: 10),
            Expanded(child: _buildSearchResults(isDark)),
          ],
        ),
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
            color: isDark ? Colors.white : const Color(0xFF0A0F1C),
          ),
          decoration: InputDecoration(
            hintText: 'Search people, orgs...',
            hintStyle: GoogleFonts.inter(
              fontSize: 14,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: AppColors.lightBackground,
            ),
            suffixIcon: _isSearching
                ? IconButton(
              icon: Icon(
                Icons.close_rounded,
                color: AppColors.lightBackground,
              ),
              onPressed: () {
                _searchController.clear();
                _performSearch('');
              },
            )
                : const Icon(
              Icons.trending_up_rounded,
              color: AppColors.lightBackground,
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
            color: AppColors.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults(bool isDark) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.accent,
        ),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
              ),
              child: Icon(
                _isSearching ? Icons.search_off_rounded : Icons.search_rounded,
                size: 64,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _isSearching
                  ? 'No matches yet'
                  : 'Try searching creators or orgs',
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

    return InkWell(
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
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundImage: NetworkImage(image),
            ),
            const SizedBox(width: 14),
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
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                      if (type == 'organization') ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified,
                          size: 14,
                          color: AppColors.accent,
                        ),
                      ]
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtext,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

}




// import 'package:flutter/material.dart';
// import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:omnimise/screens/portfolio/public_portfolio_screen.dart';
// import 'dart:async';
// import '../../utils/colors.dart';
// import '../../providers/service_providers.dart';
// import '../../providers/theme_provider.dart';
// import '../../widgets/common/custom_app_bar.dart';
// import '../organization/public_org_profile_screen.dart';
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
//     _debounce?.cancel();
//     _searchController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = ref.watch(themeProvider);
//     final bgColor = isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE8EBF0);
//     final cardColor =
//         isDark ? const Color(0xFF3A3A3C) : const Color(0xFFF3F4F6);
//
//     return Scaffold(
//       backgroundColor: bgColor,
//       appBar: CustomAppBar(
//         title: 'Search',
//         showBackButton: true,
//         actions: [
//           IconButton(
//             icon: Icon(
//               isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
//               color: Colors.white,
//               size: 22,
//             ),
//             onPressed: () {
//               ref.read(themeProvider.notifier).state = !isDark;
//             },
//           ),
//         ],
//       ),
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildSearchBar(isDark, cardColor),
//             const SizedBox(height: 20),
//             _buildResultsCount(isDark),
//             Expanded(child: _buildSearchResults(isDark)),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSearchBar(bool isDark, Color cardColor) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: Neumorphic(
//         style: NeumorphicStyle(
//           depth: isDark ? -4 : -8,
//           intensity: isDark ? 0.6 : 0.9,
//           surfaceIntensity: 0.25,
//           color: cardColor,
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
//             color: isDark ? Colors.grey.shade200 : Colors.grey.shade900,
//           ),
//           decoration: InputDecoration(
//             hintText: 'Search people, orgs...',
//             hintStyle: GoogleFonts.inter(
//               fontSize: 14,
//               color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
//             ),
//             prefixIcon: Icon(
//               Icons.search_rounded,
//               color: isDark ? Colors.grey.shade500 : Colors.grey.shade700,
//             ),
//             suffixIcon: _isSearching
//                 ? IconButton(
//                     icon: Icon(
//                       Icons.close_rounded,
//                       color:
//                           isDark ? Colors.grey.shade500 : Colors.grey.shade700,
//                     ),
//                     onPressed: () {
//                       _searchController.clear();
//                       _performSearch('');
//                     },
//                   )
//                 : Icon(
//                     Icons.trending_up_rounded,
//                     color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
//                   ),
//             border: InputBorder.none,
//             contentPadding:
//                 const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildResultsCount(bool isDark) {
//     if (_isLoading) return const SizedBox.shrink();
//     if (!_isSearching) return const SizedBox.shrink();
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: Align(
//         alignment: Alignment.centerLeft,
//         child: Text(
//           '${_searchResults.length} RESULTS FOUND',
//           style: GoogleFonts.inter(
//             fontSize: 12,
//             fontWeight: FontWeight.w700,
//             color: isDark ? Colors.grey.shade500 : AppColors.textSecondary,
//             letterSpacing: 0.5,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSearchResults(bool isDark) {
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
//             Neumorphic(
//               style: NeumorphicStyle(
//                 depth: isDark ? -4 : -8,
//                 intensity: isDark ? 0.5 : 0.7,
//                 surfaceIntensity: 0.2,
//                 boxShape: const NeumorphicBoxShape.circle(),
//                 color:
//                     isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE8EBF0),
//               ),
//               padding: const EdgeInsets.all(32),
//               child: Icon(
//                 _isSearching ? Icons.search_off_rounded : Icons.search_rounded,
//                 size: 64,
//                 color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
//               ),
//             ),
//             const SizedBox(height: 24),
//             Text(
//               _isSearching
//                   ? 'No matches yet'
//                   : 'Try searching creators or orgs',
//               style: GoogleFonts.inter(
//                 fontSize: 15,
//                 fontWeight: FontWeight.w600,
//                 color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               _isSearching
//                   ? 'Check your spelling or try different keywords'
//                   : 'Discover professionals and organizations',
//               style: GoogleFonts.inter(
//                 fontSize: 12,
//                 color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
//               ),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return ListView.separated(
//       padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
//       itemCount: _searchResults.length,
//       separatorBuilder: (context, index) => const SizedBox(height: 14),
//       itemBuilder: (context, index) {
//         final result = _searchResults[index];
//         return _buildResultCard(result, isDark);
//       },
//     );
//   }
//
//   Widget _buildResultCard(Map<String, dynamic> result, bool isDark) {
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
//     final cardColor =
//         isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE8EBF0);
//     final textColor = isDark ? Colors.grey.shade100 : Colors.grey.shade900;
//     final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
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
//         style: NeumorphicStyle(
//           depth: isDark ? 4 : 6,
//           intensity: isDark ? 0.5 : 0.7,
//           surfaceIntensity: 0.2,
//           boxShape: NeumorphicBoxShape.roundRect(
//             BorderRadius.circular(18),
//           ),
//           color: cardColor,
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(18),
//           child: Row(
//             children: [
//               Neumorphic(
//                 style: NeumorphicStyle(
//                   depth: isDark ? 3 : 5,
//                   intensity: isDark ? 0.5 : 0.65,
//                   surfaceIntensity: 0.15,
//                   color: cardColor,
//                   boxShape: const NeumorphicBoxShape.circle(),
//                 ),
//                 child: CircleAvatar(
//                   radius: 28,
//                   backgroundColor: Colors.transparent,
//                   backgroundImage: NetworkImage(image),
//                 ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Text(
//                             name,
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                             style: GoogleFonts.inter(
//                               fontSize: 15,
//                               fontWeight: FontWeight.w700,
//                               color: textColor,
//                             ),
//                           ),
//                         ),
//                         if (type == 'organization') ...[
//                           const SizedBox(width: 6),
//                           Icon(
//                             Icons.verified_rounded,
//                             size: 18,
//                             color: AppColors.primary,
//                           ),
//                         ],
//                       ],
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       subtext,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: GoogleFonts.inter(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                         color: subtextColor,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Icon(
//                 Icons.arrow_forward_ios_rounded,
//                 size: 16,
//                 color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
