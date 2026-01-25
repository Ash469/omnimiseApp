import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import 'package:google_fonts/google_fonts.dart';

class ProofDialog extends StatefulWidget {
  final String itemId;

  const ProofDialog({super.key, required this.itemId});

  @override
  State<ProofDialog> createState() => _ProofDialogState();
}

class _ProofDialogState extends State<ProofDialog> {
  final ApiService _api = ApiService();
  bool _isLoading = true;
  Map<String, dynamic>? _proofData;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchProof();
  }

  Future<void> _fetchProof() async {
    try {
      final data = await _api.getVerificationProof(widget.itemId);
      if (mounted) {
        setState(() {
          _proofData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load proof: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color kMidnight = Color(0xFF0A0F1C);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: kMidnight,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Verification Proof',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    )),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close,
                        color: Colors.white70, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Content
            if (_isLoading)
              const Center(
                  child: Padding(
                padding: EdgeInsets.all(20.0),
                child: CircularProgressIndicator(color: Colors.white),
              ))
            else if (_error != null)
              Center(
                  child: Text(_error!,
                      style: GoogleFonts.inter(
                          color: Colors.redAccent, fontSize: 14)))
            else if (_proofData != null)
              _buildProofContent(_proofData!)
            else
              Center(
                  child: Text('No proof found.',
                      style: GoogleFonts.inter(color: Colors.white70))),
          ],
        ),
      ),
    );
  }

  Widget _buildProofContent(Map<String, dynamic> data) {
    // Determine verifier info
    String verifierName = 'Unknown Verifier';
    String? verifierImage;
    String verifiedAt = 'Unknown Date';

    // 1. Verifier Info Logic
    if (data['verifiedByUserId'] != null && data['verifiedByUserId'] is Map) {
      final verifier = data['verifiedByUserId'];
      verifierName = verifier['name'] ?? verifier['username'] ?? 'User';
      verifierImage = verifier['avatarUrl'];
    } else if (data['verifierId'] != null && data['verifierId'] is Map) {
      final verifier = data['verifierId']; // Org
      verifierName = verifier['name'] ?? 'Organization';
      verifierImage = verifier['logoUrl'];
    }

    // 2. Date Logic: Prefer 'issuedAt', fallback to 'verifiedAt'
    if (data['issuedAt'] != null) {
      final date = DateTime.parse(data['issuedAt']);
      verifiedAt = '${date.year}-${date.month}-${date.day}';
    } else if (data['verifiedAt'] != null) {
      final date = DateTime.parse(data['verifiedAt']);
      verifiedAt = '${date.year}-${date.month}-${date.day}';
    }

    return Column(
      children: [
        // Green Verified Badge
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: const Icon(Icons.verified_user_rounded,
              size: 32, color: Colors.white),
        ),
        const SizedBox(height: 16),
        Text('VERIFIED',
            style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 2)),
        const SizedBox(height: 32),

        // Verifier Info
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Row(
            children: [
              if (verifierImage != null)
                CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(verifierImage),
                  onBackgroundImageError: (_, __) {},
                )
              else
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  child: Text(
                      verifierName.isNotEmpty
                          ? verifierName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(color: Colors.white)),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Verified by',
                        style: GoogleFonts.inter(
                            fontSize: 12, color: Colors.white54)),
                    const SizedBox(height: 2),
                    Text(verifierName,
                        style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Date Info (Record ID removed)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Issued Date',
                  style:
                      GoogleFonts.inter(fontSize: 13, color: Colors.white54)),
              Text(verifiedAt,
                  style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
            ],
          ),
        ),
      ],
    );
  }
}
