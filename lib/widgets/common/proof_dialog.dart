import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../proof_certificate_widget.dart';
import '../../services/verification_service.dart';

class ProofDialog extends StatefulWidget {
  final String itemId;

  const ProofDialog({super.key, required this.itemId});

  @override
  State<ProofDialog> createState() => _ProofDialogState();
}

class _ProofDialogState extends State<ProofDialog> {
  // Use VerificationService directly as in other places, or ApiService if it calls the same endpoint.
  // VerificationService.getVerificationProof typically calls the endpoint returning Map<String, dynamic>
  final VerificationService _verificationService = VerificationService();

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
      // Using verificationService to be consistent with ItemDetailDialog logic
      final data =
          await _verificationService.getVerificationProof(widget.itemId);
      if (mounted) {
        setState(() {
          _proofData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load proof: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
          ),
        );
        Navigator.pop(context); // Close the placeholder dialog
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Dialog(
        backgroundColor: Colors.transparent,
        child: const Center(
          child: CircularProgressIndicator(
              color: Color(0xFFDFFF00)), // Lime loader
        ),
      );
    }

    if (_error != null || _proofData == null) {
      // Display error nicely
      return Dialog(
          backgroundColor: const Color(0xFF161B28),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.error_outline,
                    color: Colors.redAccent, size: 48),
                const SizedBox(height: 16),
                Text(_error ?? "Proof not found",
                    style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 16),
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Close"))
              ])));
    }

    // Reuse the standardized ProofCertificateWidget
    // We wrap it in a Dialog container that matches the desired transparency/layout
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: ProofCertificateWidget(record: _proofData!),
    );
  }
}
