import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../const/baseUrl.dart';

class IntegrationIcon extends StatelessWidget {
  final String name;
  final bool isLive;
  final String? displayId;

  const IntegrationIcon({
    super.key,
    required this.name,
    required this.isLive,
    this.displayId,
  });

  IconData _getIcon() {
    switch (name.toLowerCase()) {
      case 'github':
        return Icons.code_rounded; // Or a custom asset if available
      case 'linkedin':
        return Icons.business_center_rounded; // Approximate
      case 'dribbble':
        return Icons.sports_basketball_rounded; // Brand icon substitute
      case 'leetcode':
        return Icons.terminal_rounded;
      case 'codeforces':
        return Icons.bar_chart_rounded;
      case 'hackerrank':
        return Icons.integration_instructions_rounded;
      default:
        return Icons.link_rounded;
    }
  }

  Color _getActiveColor() {
    // Brand-like colors or bright accents for connected state
    switch (name.toLowerCase()) {
      case 'github':
        return Colors.white;
      case 'linkedin':
        return const Color(0xFF0077B5);
      case 'dribbble':
        return const Color(0xFFEA4C89);
      case 'leetcode':
        return const Color(0xFFFFA116); // LeetCode Orange
      case 'codeforces':
        return const Color(0xFF1F8ACB); // Codeforces Blue
      case 'hackerrank':
        return const Color(0xFF00EA64); // HackerRank Green
      default:
        return const Color(0xFFDFFF00); // Default Lime
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = _getActiveColor();

    return GestureDetector(
      onTap: () async {
        final provider = name.toLowerCase();
        final urlString = '${baseUrl}integrations/$provider';
        final Uri url = Uri.parse(urlString);

        try {
          if (await canLaunchUrl(url)) {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          } else {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Could not launch $urlString')),
              );
            }
          }
        } catch (e) {
          print('Launch Error: $e');
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isLive
                  ? activeColor.withOpacity(0.15)
                  : Colors.white.withOpacity(0.05),
              border: Border.all(
                color: isLive
                    ? activeColor.withOpacity(0.5)
                    : Colors.white.withOpacity(0.1),
                width: 1.5,
              ),
              boxShadow: isLive
                  ? [
                      BoxShadow(
                        color: activeColor.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : [],
            ),
            child: Icon(
              _getIcon(),
              size: 24,
              color: isLive ? activeColor : Colors.white24,
            ),
          ),
          if (isLive && displayId != null && displayId!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              displayId!,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ] else if (isLive) ...[
            const SizedBox(height: 8),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                  color: activeColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: activeColor.withOpacity(0.5),
                      blurRadius: 4,
                    )
                  ]),
            ),
          ]
        ],
      ),
    );
  }
}
