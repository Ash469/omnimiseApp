import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/post_model.dart';
import '../../services/post_service.dart';
import '../../providers/feed_provider.dart';
import '../../utils/colors.dart';
import '../../widgets/loading/shimmer_loading.dart';
import '../portfolio/public_portfolio_screen.dart';
import '../organization/public_org_profile_screen.dart';

class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  static const Color kMidnight = Color(0xFF0A0F1C);
  static const Color kLime = Color(0xFFDFFF00);
  static const Color kPurple = Color(0xFFA020F0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const bool isDarkMode = true;
    final feed = ref.watch(globalFeedProvider);
    final scrollController = ref.watch(feedScrollControllerProvider);
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(globalFeedProvider);
        return ref.read(globalFeedProvider.future);
      },
      color: FeedScreen.kLime,

      backgroundColor: FeedScreen.kMidnight,
      child: feed.when(
        data: (posts) => posts.isEmpty
            ? const _EmptyState(isDarkMode)
            : ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.only(bottom: 100, top: 12),
                itemCount: posts.length,
                itemBuilder: (context, index) =>
                    _PostCard(post: posts, index: index),
              ),
        loading: () => const _LoadingState(isDarkMode),
        error: (error, _) => _ErrorState(error.toString(), isDarkMode, ref),
      ),
    );
  }
}


//import 'package:flutter/material.dart';
//import 'package:flutter_riverpod/flutter_riverpod.dart';

final feedScrollControllerProvider =
Provider<ScrollController>((ref) {
  final controller = ScrollController();
  ref.onDispose(() => controller.dispose());
  return controller;
});





class _EmptyState extends StatelessWidget {
  final bool isDarkMode;
  const _EmptyState(this.isDarkMode);
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.03),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.auto_awesome_mosaic_rounded,
                  size: 80, color: FeedScreen.kLime.withValues(alpha: 0.5)),
            ),
            const SizedBox(height: 32),
            Text('Your feed is waiting',
                style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5)),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                  'Follow people or share your first project to see updates here!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                      fontSize: 15, color: Colors.grey[500], height: 1.5)),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  final bool isDarkMode;
  const _LoadingState(this.isDarkMode);
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Shimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                      width: 54,
                      height: 54,
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle)),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                          width: 140,
                          height: 16,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6))),
                      const SizedBox(height: 8),
                      Container(
                          width: 90,
                          height: 12,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4))),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                  width: double.infinity,
                  height: 260,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28))),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final bool isDarkMode;
  final WidgetRef ref;
  const _ErrorState(this.message, this.isDarkMode, this.ref);
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle),
                child: const Icon(Icons.wifi_off_rounded,
                    size: 48, color: AppColors.error)),
            const SizedBox(height: 24),
            Text('Failed to load feed',
                style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(color: Colors.grey, height: 1.4)),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () => ref.invalidate(globalFeedProvider),
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: const Text('Refresh'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: FeedScreen.kLime,
                  foregroundColor: FeedScreen.kMidnight,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  elevation: 8,
                  shadowColor: FeedScreen.kLime.withValues(alpha: 0.4)),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostCard extends StatefulWidget {
  final List<PostModel> post;
  final int index;
  const _PostCard({required this.post, required this.index});
  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard> {
  bool _isLiked = false;

  int _likeCount = 0;
  int _currentImageIndex = 0;
  final PostService _postService = PostService();
  @override
  void initState() {
    super.initState();
    final post = widget.post[widget.index];
    _isLiked = post.isLiked;
    _likeCount = post.likes;
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _handleLike() async {
    final previousLiked = _isLiked;
    final previousCount = _likeCount;
    setState(() {
      if (_isLiked) {
        _isLiked = false;
        _likeCount--;
      } else {
        _isLiked = true;
        _likeCount++;
      }
    });
    try {
      await _postService.likePost(widget.post[widget.index].id);
    } catch (e) {
      setState(() {
        _isLiked = previousLiked;
        _likeCount = previousCount;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update like: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const themeBg = FeedScreen.kMidnight;
    const primaryText = Colors.white;
    final secondaryText = Colors.grey[500];
    final post = widget.post[widget.index];

    return Container(
      color: themeBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(post, themeBg, primaryText, secondaryText),
          if (post.media.isNotEmpty)
            _buildMediaCarousel(post.media)
          else if (post.imageUrl?.isNotEmpty ?? false) ...[
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        _FullScreenImageViewer(imageUrl: post.imageUrl!),
                  ),
                );
              },
              child: _buildPostImage(post.imageUrl!),
            ),
          ],
          _buildActionBar(post, primaryText),
          if (post.content.isNotEmpty)
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(post.content,
                    style: GoogleFonts.robotoSlab(
                        fontSize: 15,
                        height: 1.5,
                        color: Colors.white,
                        letterSpacing: 0.1))),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildHeader(
      PostModel post, Color themeBg, Color primaryText, Color? secondaryText) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _navigateToProfile(post),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.grey[800],
              backgroundImage: post.authorAvatar != null
                  ? CachedNetworkImageProvider(post.authorAvatar!)
                  : null,
              child: post.authorAvatar == null
                  ? Text(post.authorName[0],
                      style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontSize: 16))
                  : null,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                    onTap: () => _navigateToProfile(post),
                    child: Text(post.authorName,
                        style: GoogleFonts.inter(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                            letterSpacing: -0.4))),
                Text(_getTimeAgo(post.createdAt),
                    style: GoogleFonts.inter(
                        fontSize: 12,
                        color: secondaryText,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBar(PostModel post, Color primaryText) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: InkWell(
        onTap: _handleLike,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(
                  _isLiked
                      ? Icons.favorite_rounded
                      : Icons.favorite_outline_rounded,
                  size: 22,
                  color: _isLiked ? Colors.red : primaryText),
              if (_likeCount > 0) ...[
                // Like count hidden as requested, but logic kept in state
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToProfile(PostModel post) {
    if (post.authorType == 'Organization') {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => PublicOrgProfileScreen(orgId: post.authorId)));
    } else if (post.authorUsername.isNotEmpty) {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => PublicPortfolioScreen(
                  username: post.authorUsername, initialIndex: 1)));
    }
  }

  String _getTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays}d';
    if (diff.inHours > 0) return '${diff.inHours}h';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m';
    return 'now';
  }

  Widget _buildPostImage(String url) {
    if (url.startsWith('data:image')) {
      try {
        final base64String = url.split(',').last;
        return Image.memory(
          base64Decode(base64String),
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            height: 300,
            color: Colors.grey[900],
            child: const Center(
                child: Icon(Icons.broken_image, color: Colors.grey)),
          ),
        );
      } catch (e) {
        return Container(
          height: 300,
          color: Colors.grey[900],
          child: const Center(child: Icon(Icons.error, color: Colors.red)),
        );
      }
    }
    return CachedNetworkImage(
      imageUrl: url,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        height: 300,
        color: Colors.grey[900],
        child: const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        height: 300,
        color: Colors.grey[900],
        child: const Center(
          child: Icon(Icons.broken_image, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildMediaCarousel(List<String> media) {
    if (media.length == 1) {
      return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => _FullScreenImageViewer(imageUrl: media[0]),
            ),
          );
        },
        child: _buildPostImage(media[0]),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 300,
          child: PageView.builder(
            itemCount: media.length,
            onPageChanged: (index) {
              setState(() {
                _currentImageIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          _FullScreenImageViewer(imageUrl: media[index]),
                    ),
                  );
                },
                child: _buildPostImage(media[index]),
              );
            },
          ),
        ),
        if (media.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: media.asMap().entries.map((entry) {
                return Container(
                  width: 6.0,
                  height: 6.0,
                  margin: const EdgeInsets.symmetric(horizontal: 3.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentImageIndex == entry.key
                        ? FeedScreen.kLime
                        : Colors.white.withOpacity(0.2),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}

class _FullScreenImageViewer extends StatelessWidget {
  final String imageUrl;
  const _FullScreenImageViewer({required this.imageUrl});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1C),
      body: Stack(
        children: [
          Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: imageUrl.startsWith('data:image')
                  ? Image.memory(base64Decode(imageUrl.split(',').last))
                  : CachedNetworkImage(
                      imageUrl: imageUrl,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      errorWidget: (context, url, error) => const Center(
                        child: Icon(Icons.broken_image, color: Colors.grey),
                      ),
                    ),
            ),
          ),
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}
