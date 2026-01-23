import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/post_model.dart';
import '../../providers/feed_provider.dart';
import '../../utils/colors.dart';
import '../../widgets/animations/animation_widgets.dart';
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
    const bool isDarkMode = true; // Forced brand theme
    final feed = ref.watch(globalFeedProvider);

    return Scaffold(
      backgroundColor: kMidnight,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(globalFeedProvider);
          return ref.read(globalFeedProvider.future);
        },
        color: kMidnight,
        backgroundColor: kLime,
        child: feed.when(
          data: (posts) => posts.isEmpty
              ? const _EmptyState(isDarkMode)
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100, top: 12),
                  itemCount: posts.length,
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, index) => FadeSlideAnimation(
                    delay: Duration(milliseconds: 100 * index),
                    duration: const Duration(milliseconds: 600),
                    child: _PostCard(post: posts, index: index),
                  ),
                ),
          loading: () => const _LoadingState(isDarkMode),
          error: (error, _) => _ErrorState(error.toString(), isDarkMode, ref),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isDarkMode;
  const _EmptyState(this.isDarkMode);
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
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
    return Center(
      child: Padding(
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

  @override
  void initState() {
    super.initState();
    _isLiked = widget.post[widget.index].isLiked;
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _handleLike() {
    setState(() => _isLiked = !_isLiked);
  }

  @override
  Widget build(BuildContext context) {
    const themeBg = FeedScreen.kMidnight;
    const primaryText = Colors.white;
    final secondaryText = Colors.grey[500];
    final post = widget.post[widget.index];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: themeBg,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 40,
              offset: const Offset(0, 20))
        ],
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.06), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(post, themeBg, primaryText, secondaryText),
          if (post.content.isNotEmpty)
            Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(post.content,
                    style: GoogleFonts.outfit(
                        fontSize: 15,
                        height: 1.6,
                        color: Colors.grey[300],
                        letterSpacing: 0.2))),
          if (post.imageUrl?.isNotEmpty ?? false) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.network(post.imageUrl!,
                    width: double.infinity,
                    height: 320,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) =>
                        progress == null
                            ? child
                            : Container(
                                height: 320,
                                color: Colors.grey[900],
                                child: const Center(
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2)))),
              ),
            ),
          ],
          _buildActionBar(post, primaryText),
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
            child: Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                      colors: [FeedScreen.kPurple, FeedScreen.kLime],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight)),
              child: CircleAvatar(
                radius: 24,
                backgroundColor: themeBg,
                backgroundImage: post.authorAvatar != null
                    ? NetworkImage(post.authorAvatar!)
                    : null,
                child: post.authorAvatar == null
                    ? Text(post.authorName[0],
                        style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w800,
                            color: FeedScreen.kLime,
                            fontSize: 18))
                    : null,
              ),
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
                        style: GoogleFonts.outfit(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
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
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(22)),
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
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'just now';
  }
}
