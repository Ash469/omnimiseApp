import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/education_model.dart';
import '../../models/experience_model.dart';
import '../../models/project_model.dart';
import '../../models/skill_cert_publica_model.dart';
import '../../utils/colors.dart';
import '../month_year_picker.dart';
import 'highlight_story_builder.dart';

class HighlightsScreen extends StatefulWidget {
  final String category;
  final List<dynamic> items;
  final IconData categoryIcon;

  const HighlightsScreen({
    Key? key,
    required this.category,
    required this.items,
    required this.categoryIcon,
  }) : super(key: key);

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
      getMonthName: getMonthName,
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
      backgroundColor: AppColors.primaryDark,
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            GestureDetector(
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
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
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
              const CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage('https://i.pravatar.cc/100?img=5'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'alex_rivera • ${widget.category}',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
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
