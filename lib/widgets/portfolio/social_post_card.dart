import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/post_model.dart';
import '../common/item_detail_dialog.dart';

class SocialPostCard extends StatefulWidget {
  final PostModel post;
  final VoidCallback onTap;
  final bool showLikesCount;

  const SocialPostCard({
    super.key,
    required this.post,
    required this.onTap,
    this.showLikesCount = false,
  });

  @override
  State<SocialPostCard> createState() => _SocialPostCardState();
}

class _SocialPostCardState extends State<SocialPostCard> {
  int _currentImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    // These colors are passed as consts in original code, we can define them here or pass them.
    // Using hardcoded for consistency with the portfolio screens to avoid passing too many params.
    // kMidnight is usually the background, but here we are in a card.
    // kLime is 0xFFDFFF00.

    final post = widget.post;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image or Carousel
            if (post.media.length > 1)
              _buildCarousel(post.media)
            else if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
              CachedNetworkImage(
                imageUrl: post.imageUrl!,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) =>
                    _buildFallbackGridIcon(Icons.article_outlined),
                placeholder: (_, __) => Container(color: Colors.white10),
              )
            else
              _buildFallbackGridIcon(Icons.article_outlined),

            // Gradient Overlay
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 100,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.9),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Banner Content
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.merriweather(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (widget.showLikesCount)
                          Text(
                            "${post.likes} Likes",
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              color: Colors.white70,
                            ),
                          ),

                        if (post.media.length > 1)
                          Text(
                            "${_currentImageIndex + 1}/${post.media.length}",
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              color: const Color(0xFFDFFF00),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),


                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //   children: [
                    //     Text(
                    //       "${post.likes} Likes",
                    //       style: GoogleFonts.inter(
                    //         fontSize: 10,
                    //         color: Colors.white70,
                    //       ),
                    //     ),
                    //     // Show page indicator if carousel
                    //     if (post.media.length > 1)
                    //       Text(
                    //         "${_currentImageIndex + 1}/${post.media.length}",
                    //         style: GoogleFonts.inter(
                    //           fontSize: 10,
                    //           color: const Color(0xFFDFFF00),
                    //           fontWeight: FontWeight.w600,
                    //         ),
                    //       ),
                    //   ],
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarousel(List<String> media) {
    return PageView.builder(
      itemCount: media.length,
      onPageChanged: (index) {
        setState(() {
          _currentImageIndex = index;
        });
      },
      itemBuilder: (context, index) {
        return CachedNetworkImage(
          imageUrl: media[index],
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) =>
              _buildFallbackGridIcon(Icons.broken_image_outlined),
          placeholder: (_, __) => Container(color: Colors.white10),
        );
      },
    );
  }

  Widget _buildFallbackGridIcon(IconData icon) {
    return Container(
      color: Colors.white.withOpacity(0.05),
      alignment: Alignment.center,
      child: Icon(icon, size: 32, color: Colors.white24),
    );
  }
}
