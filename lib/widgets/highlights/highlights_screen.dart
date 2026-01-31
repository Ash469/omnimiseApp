import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../../utils/colors.dart';
import './highlight_story_builder.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HighlightsScreen extends StatefulWidget {
  final String category;
  final List<dynamic> items;
  final IconData categoryIcon;
  final String userName;
  final String? userAvatar;

  const HighlightsScreen({
    super.key,
    required this.category,
    required this.items,
    required this.categoryIcon,
    required this.userName,
    this.userAvatar,
  });

  @override
  State<HighlightsScreen> createState() => _HighlightsScreenState();
}

class _HighlightsScreenState extends State<HighlightsScreen>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  int _currentIndex = 0;
  late final HighlightStoryBuilder storyBuilder;
  @override
  void initState() {
    super.initState();
    storyBuilder = HighlightStoryBuilder(
      categoryIcon: widget.categoryIcon,
    );
    _pageController = PageController();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _next();
        }
      });
    _animationController.forward();
  }

  void _next() {
    if (_currentIndex < widget.items.length - 1) {
      _currentIndex++;
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _animationController
        ..reset()
        ..forward();
    } else {
      Navigator.pop(context);
    }
  }

  void _previous() {
    if (_currentIndex > 0) {
      _currentIndex--;
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _animationController
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Glassy Background
          Positioned.fill(
            child: widget.userAvatar != null
                ? CachedNetworkImage(
                    imageUrl: widget.userAvatar!,
                    fit: BoxFit.cover,
                  )
                : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryDark,
                          AppColors.primary.withOpacity(0.5),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: Container(
                color: Colors.black.withOpacity(0.4),
              ),
            ),
          ),

          SafeArea(
            child: Stack(
              children: [
                // Main content
                GestureDetector(
                  onVerticalDragUpdate: (details) {
                    if (details.delta.dy > 10) {
                      Navigator.pop(context);
                    }
                  },
                  onTapDown: (details) {
                    final width = MediaQuery.of(context).size.width;
                    if (details.globalPosition.dx < width / 2) {
                      _previous();
                    } else {
                      _next();
                    }
                  },
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.items.length,
                    onPageChanged: (index) {
                      setState(() => _currentIndex = index);
                    },
                    itemBuilder: (_, index) {
                      return storyBuilder.build(widget.items[index]);
                    },
                  ),
                ),

                // Top bar with progress
                _buildTopBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // Progress indicators
          Row(
            children: List.generate(widget.items.length, (index) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: AnimatedBuilder(
                    animation: _animationController,
                    builder: (_, __) {
                      return LinearProgressIndicator(
                        value: index < _currentIndex
                            ? 1
                            : index == _currentIndex
                                ? _animationController.value
                                : 0,
                        backgroundColor: Colors.white24,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                      );
                    },
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),

          // User info and close button
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage:
                    (widget.userAvatar != null && widget.userAvatar!.isNotEmpty)
                        ? CachedNetworkImageProvider(widget.userAvatar!)
                        : null,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: (widget.userAvatar == null || widget.userAvatar!.isEmpty)
                    ? Text(
                        widget.userName.isNotEmpty
                            ? widget.userName[0].toUpperCase()
                            : '?',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.userName,
                      style: GoogleFonts.merriweather(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      widget.category,
                      style: GoogleFonts.merriweather(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
