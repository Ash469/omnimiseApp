import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/education_model.dart';
import '../models/experience_model.dart';
import '../models/project_model.dart';
import '../models/user_model.dart';
import '../utils/colors.dart';

class PortfolioSharedWidgets {

  static Widget buildCompactHeader(
      UserModel user,
      String roleTitle,
      String roleDescription,
      ) {
    return Column(
      children: [
        const SizedBox(height: 16),
        Center(
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: NetworkImage(
                    (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                        ? user.avatarUrl!
                        : 'https://i.pravatar.cc/300?img=5'),
                fit: BoxFit.cover,
              ),
              border: Border.all(color: const Color(0xFF128C7E), width: 4),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF128C7E).withOpacity(0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF128C7E), Color(0xFF0D6B5F)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            "VERIFIED PORTFOLIO",
            style: GoogleFonts.inter(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          user.name,
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          roleTitle,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF128C7E),
            letterSpacing: 0.5,
          ),
        ),
        if (roleDescription.isNotEmpty) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              roleDescription,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: Colors.grey[600],
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  static Widget buildCompactActionButtons(VoidCallback onConnect, VoidCallback onDocument) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: ElevatedButton.icon(
              onPressed: onConnect,
              icon: const Icon(Icons.chat_bubble_outline, size: 18),
              label: Text(
                "Connect",
                style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF128C7E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 1,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF128C7E), width: 1.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                icon: const Icon(Icons.description_outlined, color: Color(0xFF128C7E), size: 20),
                onPressed: onDocument,
                padding: const EdgeInsets.all(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildCompactSummaryCard(String title, String subtitle, IconData icon) {
    return Container(
      width: 110,  // Changed from 110 to 105
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(10),  // Changed from 12 to 10
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF128C7E).withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF128C7E).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: const Color(0xFF128C7E)),  // Changed from 18 to 16
          ),
          const SizedBox(height: 6),  // Changed from 8 to 6
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 9,  // Changed from 10 to 9
              color: Colors.grey[500],
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 11,  // Changed from 12 to 11
              fontWeight: FontWeight.w700,
              color: const Color(0xFF333333),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildFormalCard({
    required String title,
    required String subtitle,
    String? metaInfo,
    String? location,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF128C7E).withOpacity(0.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified, size: 10, color: Color(0xFF43A047)),
                          const SizedBox(width: 3),
                          Text(
                            "VERIFIED",
                            style: GoogleFonts.inter(
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF2E7D32),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF128C7E),
                  ),
                ),
                if (metaInfo != null || location != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (metaInfo != null) ...[
                        Icon(Icons.calendar_today_outlined, size: 12, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          metaInfo,
                          style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[500]),
                        ),
                      ],
                      if (metaInfo != null && location != null) const SizedBox(width: 10),
                      if (location != null) ...[
                        Icon(Icons.location_on_outlined, size: 12, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          location,
                          style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[500]),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}