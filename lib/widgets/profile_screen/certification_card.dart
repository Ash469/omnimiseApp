import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/certification_model.dart';
import '../../services/api_service.dart';
import '../../widgets/common/proof_dialog.dart';
import '../forms/edit_certification_screen.dart';

class CertificationCard extends StatefulWidget {
  final CertificationModel certification;
  final VoidCallback? onTap;
  final bool? isInPortfolio;
  final VoidCallback? onVisibilityToggle;

  const CertificationCard({
    super.key,
    required this.certification,
    this.onTap,
    this.isInPortfolio,
    this.onVisibilityToggle,
  });

  @override
  State<CertificationCard> createState() => _CertificationCardState();
}

class _CertificationCardState extends State<CertificationCard> {
  late bool isVisible;

  @override
  void initState() {
    super.initState();
    isVisible = true; // Default to visible
  }

  @override
  void didUpdateWidget(CertificationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update if needed
  }

  @override
  Widget build(BuildContext context) {
    final bool isActive = widget.isInPortfolio ?? isVisible;
    const Color kMidnight = Color(0xFF0A0F1C);
    const Color kActiveBorder = Color(0xFF4A5565);

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: kMidnight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? kActiveBorder : Colors.white.withOpacity(0.05),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Area (Fixed Height) - Blue/Cyan gradient for certifications
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF1E3A8A), // Deep Blue
                      const Color(0xFF0891B2), // Cyan
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: widget.certification.media.isNotEmpty
                    ? CachedNetworkImage(
                  imageUrl: widget.certification.media[0],
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (_, __) =>
                      Container(color: Colors.white10),
                )
                    : _buildPlaceholderIcon(),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Certification Title
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.certification.title,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _buildActionIcons(isActive),
                      ],
                    ),

                    const SizedBox(height: 4),
                    Text(
                      widget.certification.issuer,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),

                    // Verification & Expiration Row
                    Row(
                      children: [
                        _buildVerificationTag(),
                        const SizedBox(width: 8),
                        if (!widget.certification.doesNotExpire &&
                            widget.certification.expirationYear != null)
                          _buildExpirationTag(),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF1E3A8A).withOpacity(0.3),
            const Color(0xFF0891B2).withOpacity(0.3),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.workspace_premium_rounded,
          size: 40,
          color: Colors.white38,
        ),
      ),
    );
  }

  Widget _buildExpirationTag() {
    final expYear = widget.certification.expirationYear;
    final expMonth = widget.certification.expirationMonth;
    final currentYear = DateTime.now().year;

    bool isExpired = false;
    if (expYear != null) {
      final expirationYearInt = int.tryParse(expYear);
      if (expirationYearInt != null && expirationYearInt < currentYear) {
        isExpired = true;
      } else if (expirationYearInt == currentYear && expMonth != null) {
        final monthNames = [
          'January', 'February', 'March', 'April', 'May', 'June',
          'July', 'August', 'September', 'October', 'November', 'December'
        ];
        final expMonthIndex = monthNames.indexOf(expMonth) + 1;
        if (expMonthIndex > 0 && expMonthIndex < DateTime.now().month) {
          isExpired = true;
        }
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isExpired
            ? Colors.red.withOpacity(0.1)
            : Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isExpired
              ? Colors.red.withOpacity(0.3)
              : Colors.blue.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        isExpired ? 'EXPIRED' : 'VALID',
        style: GoogleFonts.inter(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: isExpired ? Colors.redAccent : Colors.blueAccent,
        ),
      ),
    );
  }

  Widget _buildVerificationTag() {
    final isVerified =
        widget.certification.verificationStatus.toLowerCase() == 'approved' ||
            widget.certification.verificationStatus.toLowerCase() == 'verified';
    if (isVerified) {
      return GestureDetector(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) =>
                ProofDialog(itemId: widget.certification.id),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.green.withOpacity(0.3), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified_rounded,
                  size: 10, color: Colors.greenAccent),
              const SizedBox(width: 4),
              Text('PROOF',
                  style: GoogleFonts.inter(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.greenAccent)),
            ],
          ),
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text('UNVERIFIED',
            style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: Colors.white38)),
      );
    }
  }

  Widget _buildActionIcons(bool isActive) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: widget.onVisibilityToggle ??
                  () async {
                setState(() => isVisible = !isVisible);
                try {
                  await ApiService().updateCertification(
                      widget.certification.id, {'isVisible': isVisible});
                } catch (e) {
                  setState(() => isVisible = !isVisible);
                }
              },
          child: Icon(
            (widget.isInPortfolio ?? isVisible)
                ? Icons.visibility_rounded
                : Icons.visibility_off_rounded,
            size: 20,
            color: (widget.isInPortfolio ?? isVisible)
                ? const Color(0xFFDFFF00)
                : Colors.white70,
          ),
        ),
        if (widget.certification.verificationStatus.toLowerCase() !=
            'approved' &&
            widget.certification.verificationStatus.toLowerCase() !=
                'verified') ...[
          const SizedBox(width: 20),
          GestureDetector(
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => EditCertificationScreen(
                          certification: widget.certification)));
            },
            child: const Icon(Icons.edit_outlined,
                size: 20, color: Colors.white30),
          ),
        ],
      ],
    );
  }
}