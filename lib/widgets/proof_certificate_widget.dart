import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../screens/portfolio/public_portfolio_screen.dart';
import '../screens/organization/public_org_profile_screen.dart';

class ProofCertificateWidget extends StatelessWidget {
  final Map<String, dynamic> record;

  const ProofCertificateWidget({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    // 1. Data Extraction Logic (Matching React)
    final proof = record;

    // Check if it's an external verifier (no ID, but has name)
    // In React: const isExternal = !proof.verifierId && !proof.verifiedByUserId && !!proof.verifierName;
    // verifierId/verifiedByUserId might be full objects or strings in map

    dynamic verifierIdObj = proof['verifierId'];
    dynamic verifiedByUserObj = proof['verifiedByUserId'];
    String? verifierNameStr = proof['verifierName'];

    bool hasVerifierId = verifierIdObj != null;
    bool hasVerifiedByUserId = verifiedByUserObj != null;
    bool hasVerifierName =
        verifierNameStr != null && verifierNameStr.isNotEmpty;

    bool isOrg = hasVerifierId;
    bool isExternal = !hasVerifierId && !hasVerifiedByUserId && hasVerifierName;

    // Display Verifier Object
    dynamic displayVerifier;
    if (isOrg) {
      displayVerifier = verifierIdObj;
    } else if (isExternal) {
      displayVerifier = {
        'name': verifierNameStr,
        'email': proof['verifierEmail']
      };
    } else {
      displayVerifier = verifiedByUserObj;
    }

    if (displayVerifier == null) return const SizedBox.shrink();

    // Verifier Details
    String name = 'Unknown Verifier';
    String? image;
    String? subtext;
    String? link;

    if (displayVerifier is Map) {
      name = displayVerifier['name'] ??
          displayVerifier['username'] ??
          proof['verifierName'] ??
          'Unknown Verifier';
      // Logo logic: logo || logoUrl || avatarUrl
      image = displayVerifier['logo'] ??
          displayVerifier['logoUrl'] ??
          displayVerifier['avatarUrl'];
    } else if (displayVerifier is String) {
      // Fallback if ID is string but not populated (shouldn't happen with getProof typically)
      name = "Verifier ID: $displayVerifier";
    }

    // Avatar Fallback
    if (image == null || image.isEmpty) {
      image =
          "https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=161B28&color=fff";
    }

    // Subtext
    if (isOrg) {
      subtext = 'Organization';
    } else if (isExternal) {
      subtext = 'External Verifier (${displayVerifier['email'] ?? 'N/A'})';
    } else {
      subtext = 'Omnimise User';
    }

    // Formatting Date
    DateTime? issuedAt;
    if (proof['issuedAt'] != null) {
      issuedAt = DateTime.tryParse(proof['issuedAt'].toString());
    }
    final formattedDate =
        issuedAt != null ? DateFormat('MMMM d, yyyy').format(issuedAt) : 'N/A';

    final formattedTime =
        issuedAt != null ? DateFormat('hh:mm a').format(issuedAt) : 'N/A';

    // Link/Navigation details
    String? uniqueId;
    if (isOrg && displayVerifier is Map) {
      uniqueId = displayVerifier['slug'] ?? displayVerifier['_id'];
    } else if (!isExternal && displayVerifier is Map) {
      uniqueId = displayVerifier['username'] ?? displayVerifier['_id'];
    }

    final isClickable = !isExternal && uniqueId != null;

    void navigateToVerifier() {
      if (!isClickable) return;
      if (isOrg) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PublicOrgProfileScreen(orgId: uniqueId!),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PublicPortfolioScreen(
              username: uniqueId!,
              initialIndex: 1,
            ),
          ),
        );
      }
    }

    return Container(
      // Dialog-like styling handled by container
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF161B28),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Stack(
        children: [
          // Subtle Glows (Simulated with Containers/Gradients or CustomPaint)
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: const Color(0xFFDFFF00).withOpacity(0.05),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: const Color(0xFFDFFF00).withOpacity(0.05),
                      blurRadius: 80)
                ],
              ),
            ),
          ),

          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Header - Verified Badge
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 40, bottom: 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF0A0F1C),
                      const Color(0xFF0A0F1C).withOpacity(0),
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    // Badge
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDFFF00),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFDFFF00).withOpacity(0.3),
                            blurRadius: 30,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(Icons.check_rounded,
                            color: Colors.black, size: 40),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Verified Proof",
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Content Body
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  children: [
                    // Verifier Info
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A0F1C),
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: InkWell(
                        onTap: isClickable ? navigateToVerifier : null,
                        borderRadius: BorderRadius.circular(16),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.2)),
                                image: DecorationImage(
                                  image: NetworkImage(image),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "VERIFIED BY",
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white54,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        name,
                                        style: GoogleFonts.inter(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: isClickable
                                              ? const Color(0xFFDFFF00)
                                              : Colors.white,
                                          decoration: isClickable
                                              ? TextDecoration.underline
                                              : null,
                                        ),
                                      ),
                                      if (isExternal) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4, vertical: 2),
                                          decoration: BoxDecoration(
                                            color:
                                                Colors.white.withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            "EMAIL",
                                            style: GoogleFonts.inter(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white70,
                                            ),
                                          ),
                                        ),
                                      ]
                                    ],
                                  ),
                                  Text(
                                    subtext,
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: Colors.white38,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Details Grid
                    Row(
                      children: [
                        Expanded(child: _buildInfoCard("Date", formattedDate)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildInfoCard("Time", formattedTime)),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Footer Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDFFF00).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                            color: const Color(0xFFDFFF00).withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified_rounded,
                              size: 12, color: Color(0xFFDFFF00)),
                          const SizedBox(width: 6),
                          Text(
                            "VERIFIED ON OMNIMISE",
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFDFFF00),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),

          // Pull Down Handle
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0F1C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white54,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
