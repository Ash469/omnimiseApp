import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/colors.dart';
import 'package:cached_network_image/cached_network_image.dart';

// ===== GLASSMORPHISM CARD =====
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double? borderRadius;
  final bool isDark;

  const GlassCard({
    Key? key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.isDark = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.05)
            : Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(borderRadius ?? 20),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.1)
              : Colors.black.withOpacity(0.05),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ===== GRADIENT CARD =====
class GradientCard extends StatelessWidget {
  final Widget child;
  final List<Color> gradientColors;
  final EdgeInsets? padding;
  final double? borderRadius;

  const GradientCard({
    Key? key,
    required this.child,
    required this.gradientColors,
    this.padding,
    this.borderRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius ?? 20),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ===== ANIMATED SHIMMER CARD =====
class ShimmerCard extends StatefulWidget {
  final Widget child;
  final bool isDark;

  const ShimmerCard({
    Key? key,
    required this.child,
    this.isDark = false,
  }) : super(key: key);

  @override
  State<ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<ShimmerCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1.0 - _controller.value * 2, 0),
              end: Alignment(1.0 - _controller.value * 2, 0),
              colors: widget.isDark
                  ? [
                      AppColors.darkCard,
                      AppColors.darkCard.withOpacity(0.5),
                      AppColors.darkCard,
                    ]
                  : [
                      AppColors.lightCard,
                      AppColors.lightCard.withOpacity(0.5),
                      AppColors.lightCard,
                    ],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: widget.child,
        );
      },
    );
  }
}

// ===== NEUMORPHIC BUTTON =====
class NeumorphicButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool isDark;

  const NeumorphicButton({
    Key? key,
    required this.child,
    required this.onTap,
    this.isDark = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.5)
                  : Colors.grey.withOpacity(0.2),
              offset: const Offset(4, 4),
              blurRadius: 8,
            ),
            BoxShadow(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.white.withOpacity(0.9),
              offset: const Offset(-4, -4),
              blurRadius: 8,
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

// ===== FLOATING ACTION BUTTON (FAB) =====
class GenZFAB extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isDark;

  const GenZFAB({
    Key? key,
    required this.icon,
    required this.onTap,
    this.isDark = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.accentGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.lightAccent.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}

// ===== BADGE =====
class GenZBadge extends StatelessWidget {
  final String text;
  final Color? color;
  final bool isDark;

  const GenZBadge({
    Key? key,
    required this.text,
    this.color,
    this.isDark = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: (color ?? AppColors.lightAccent).withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color ?? AppColors.lightAccent,
          width: 1,
        ),
      ),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color ?? AppColors.lightAccent,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ===== PROFILE AVATAR =====
class GenZAvatar extends StatelessWidget {
  final String? imageUrl;
  final String initials;
  final double size;
  final bool showBorder;
  final bool showOnlineIndicator;

  const GenZAvatar({
    Key? key,
    this.imageUrl,
    required this.initials,
    this.size = 60,
    this.showBorder = true,
    this.showOnlineIndicator = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: imageUrl == null
                ? LinearGradient(
                    colors: AppColors.primaryGradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            border: showBorder
                ? Border.all(
                    color: AppColors.lightAccent,
                    width: 3,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: AppColors.lightAccent.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: (imageUrl != null && imageUrl!.isNotEmpty)
              ? ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: imageUrl!,
                    fit: BoxFit.cover,
                    errorWidget: (context, error, stackTrace) => Center(
                      child: Text(
                        initials.isNotEmpty ? initials[0].toUpperCase() : '?',
                        style: GoogleFonts.inter(
                          fontSize: size * 0.4,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    placeholder: (_, __) => Container(color: Colors.white10),
                  ),
                )
              : Center(
                  child: Text(
                    initials.isNotEmpty ? initials[0].toUpperCase() : '?',
                    style: GoogleFonts.inter(
                      fontSize: size * 0.4,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
        ),
        if (showOnlineIndicator)
          Positioned(
            bottom: 2,
            right: 2,
            child: Container(
              width: size * 0.22,
              height: size * 0.22,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
