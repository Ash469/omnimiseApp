import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/verification_record_model.dart';

class ProofCertificateWidget extends StatelessWidget {
  final VerificationRecordModel? record;

  const ProofCertificateWidget({super.key, this.record});

  @override
  Widget build(BuildContext context) {
    if (record == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0F1C),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 48, color: Colors.amber),
            const SizedBox(height: 16),
            Text(
              "Verification Proof Not Available",
              style: GoogleFonts.merriweather(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "We couldn't verify the authenticity of this item on the blockchain.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: Colors.white60),
            ),
            const SizedBox(height: 32),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0F1C),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "VERIFICATION PROOF",
                style: GoogleFonts.spaceMono(
                  color: Colors.white38,
                  fontSize: 12,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF00FF94).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF00FF94)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_user_rounded,
                        size: 14, color: Color(0xFF00FF94)),
                    const SizedBox(width: 4),
                    Text(
                      "VERIFIED",
                      style: GoogleFonts.spaceMono(
                        color: const Color(0xFF00FF94),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Certificate Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.03),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
              image: const DecorationImage(
                image: NetworkImage(
                    "https://www.transparenttextures.com/patterns/cubes.png"),
                opacity: 0.1,
                repeat: ImageRepeat.repeat,
              ),
            ),
            child: Column(
              children: [
                const Icon(Icons.workspace_premium_rounded,
                    size: 64, color: Color(0xFFDFFF00)),
                const SizedBox(height: 16),
                Text(
                  "Certificate of Authenticity",
                  style: GoogleFonts.merriweather(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                _buildInfoRow(
                    "Start Date", DateFormat.yMMMd().format(record!.issuedAt)),
                _buildInfoRow(
                    "Verification ID", _shortenId(record!.id ?? 'N/A')),
                _buildInfoRow(
                    "Verifier", record!.verifierId ?? 'Omnimise System'),
                _buildInfoRow("Method", "Blockchain Consensus"),
                const SizedBox(height: 16),
                const Divider(color: Colors.white10),
                const SizedBox(height: 16),
                Text(
                  "The metadata for this item has been cryptographically verified and recorded on the Omnimise ledger.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    color: Colors.white54,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "Close Certificate",
                style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.white54,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.spaceMono(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _shortenId(String id) {
    if (id.length < 10) return id;
    return "${id.substring(0, 6)}...${id.substring(id.length - 4)}";
  }
}
