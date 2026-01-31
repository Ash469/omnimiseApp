// Post Detail Screen (Instagram-like)
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../models/post_model.dart';

class PostDetailScreen extends StatefulWidget {
  final int initialIndex;
  final List<PostModel> posts;
  const PostDetailScreen(
      {Key? key, required this.initialIndex, required this.posts})
      : super(key: key);

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  late PageController _pageController;
  late int _currentIndex;
  late List<bool> _likedPosts;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _likedPosts = List.generate(
        widget.posts.length, (index) => widget.posts[index].isLiked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemCount: widget.posts.length,
        itemBuilder: (context, index) {
          final post = widget.posts[index];
          return Stack(
            children: [
              Center(
                  child: CachedNetworkImage(
                      imageUrl: post.imageUrl ?? '',
                      fit: BoxFit.cover,
                      width: double.infinity,
                      placeholder: (_, __) => Container(color: Colors.white10),
                      errorWidget: (_, __, ___) =>
                          const Center(child: Icon(Icons.error)))),
              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundImage: (post.authorAvatar != null &&
                                    post.authorAvatar!.isNotEmpty)
                                ? CachedNetworkImageProvider(post.authorAvatar!)
                                : null,
                            child: (post.authorAvatar == null ||
                                    post.authorAvatar!.isEmpty)
                                ? Text(
                                    post.authorName.isNotEmpty
                                        ? post.authorName[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.white),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Text('alex_rivera',
                                  style: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600))),
                          IconButton(
                              icon: const Icon(Icons.more_vert,
                                  color: Colors.white),
                              onPressed: () {}),
                          IconButton(
                              icon:
                                  const Icon(Icons.close, color: Colors.white),
                              onPressed: () => Navigator.pop(context)),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(post.content,
                                    style: GoogleFonts.inter(
                                        color: Colors.white, fontSize: 14)),
                                const SizedBox(height: 4),
                                Text(
                                    '${post.likes + (_likedPosts[index] ? 1 : 0)} likes',
                                    style: GoogleFonts.inter(
                                        color: Colors.white70, fontSize: 12)),
                              ],
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                    _likedPosts[index]
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: _likedPosts[index]
                                        ? Colors.red
                                        : Colors.white,
                                    size: 28),
                                onPressed: () => setState(() =>
                                    _likedPosts[index] = !_likedPosts[index]),
                              ),
                              IconButton(
                                  icon: const Icon(Icons.chat_bubble_outline,
                                      color: Colors.white, size: 26),
                                  onPressed: () {}),
                              IconButton(
                                  icon: const Icon(Icons.send,
                                      color: Colors.white, size: 26),
                                  onPressed: () {}),
                              IconButton(
                                  icon: const Icon(Icons.bookmark_border,
                                      color: Colors.white, size: 26),
                                  onPressed: () {}),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
