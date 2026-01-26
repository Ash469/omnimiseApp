import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omnimise/screens/portfolio/public_portfolio_screen.dart';
import 'dart:async';
import '../../utils/colors.dart';
import '../../providers/service_providers.dart';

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
  final isDark = true;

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
    final bgColor = const Color(0xFF0A0F1C);
    final cardColor = const Color(0xFF1A1A2E);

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
            _buildSearchBar(cardColor),
            const SizedBox(height: 20),
            _buildResultsCount(),
            const SizedBox(height: 10),
            Expanded(child: _buildSearchResults()),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(Color cardColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.black.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: _performSearch,
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            hintText: 'Search people, orgs...',
            hintStyle: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey.shade500,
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

  Widget _buildResultsCount() {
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

  Widget _buildSearchResults() {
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
                color: Colors.white.withOpacity(0.05),
              ),
              child: Icon(
                _isSearching ? Icons.search_off_rounded : Icons.search_rounded,
                size: 64,
                color: Colors.grey.shade600,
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
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isSearching
                  ? 'Check your spelling or try different keywords'
                  : 'Discover professionals and organizations',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.grey.shade600,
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
        return _buildResultCard(result);
      },
    );
  }

  Widget _buildResultCard(Map<String, dynamic> result) {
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
            // CircleAvatar(
            //   radius: 24,
            //   backgroundImage: NetworkImage(image),
            // ),
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.accent.withOpacity(0.2),
              backgroundImage:
              (imageUrl != null && imageUrl.isNotEmpty)
                  ? NetworkImage(imageUrl)
                  : null,
              child: (imageUrl == null || imageUrl.isEmpty)
                  ? Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              )
                  : null,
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
                            color: Colors.white,
                          ),
                        ),
                      ),
                      // if (type == 'organization') ...[
                      //   const SizedBox(width: 4),
                      //   const Icon(
                      //     Icons.verified,
                      //     size: 14,
                      //     color: AppColors.accent,
                      //   ),
                      // ]
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtext,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.grey.shade400,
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