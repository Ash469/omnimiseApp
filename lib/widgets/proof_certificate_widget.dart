import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class ProofCertificateWidget extends StatelessWidget {
  final Map<String, dynamic> record;

  const ProofCertificateWidget({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    // Extract data safely
    final verifierName = record['verifierId'] is Map
        ? (record['verifierId']['name'] ?? 'Unknown Verifier')
        : 'Unknown Verifier';

    // Parse Issue Date
    DateTime? issuedAt;
    if (record['issuedAt'] != null) {
      issuedAt = DateTime.tryParse(record['issuedAt'].toString());
    }
    final formattedDate =
        issuedAt != null ? DateFormat('MMMM d, yyyy').format(issuedAt) : 'N/A';

    final method = record['verificationMethod'] ?? 'Standard Verification';
    final hash = record['blockchainHash'] ?? '';
    final status = record['status'] ?? 'issued';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0F1C), // kMidnight
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle Bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Title
          Center(
            child: Icon(Icons.verified_rounded,
                size: 48, color: const Color(0xFF00D9FF)), // Cyan for trust
          ),
          const SizedBox(height: 16),
          Text(
            "Verification Certificate",
            textAlign: TextAlign.center,
            style: GoogleFonts.merriweather(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "This item has been officially verified.",
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white60,
            ),
          ),
          const SizedBox(height: 32),

          // Details Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Column(
              children: [
                _buildDetailRow("Verified By", verifierName),
                _buildDivider(),
                _buildDetailRow("Issued On", formattedDate),
                _buildDivider(),
                _buildDetailRow("Method", method),
                _buildDivider(),
                _buildDetailRow("Status", status.toUpperCase(), isBadge: true),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Blockchain Hash
          if (hash.isNotEmpty) ...[
            Text(
              "BLOCKCHAIN PROOF",
              style: GoogleFonts.spaceMono(
                fontSize: 10,
                color: Colors.white38,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Row(
                children: [
                  Icon(Icons.token_outlined, size: 16, color: Colors.white38),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      hash,
                      style: GoogleFonts.spaceMono(
                        fontSize: 11,
                        color: Colors.white60,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded,
                        size: 16, color: Colors.white54),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: hash));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Hash copied to clipboard')),
                      );
                    },
                  )
                ],
              ),
            )
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBadge = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.white54,
            ),
          ),
          if (isBadge)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.green,
                ),
              ),
            )
          else
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(color: Colors.white.withOpacity(0.08), height: 16);
  }
}
