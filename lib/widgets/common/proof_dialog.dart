import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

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
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Verification Proof', style: AppTextStyles.h3),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 16),

            // Content
            if (_isLoading)
              const Center(
                  child: Padding(
                padding: EdgeInsets.all(20.0),
                child: CircularProgressIndicator(color: AppColors.primary),
              ))
            else if (_error != null)
              Center(
                  child: Text(_error!,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.error)))
            else if (_proofData != null)
              _buildProofContent(_proofData!)
            else
              const Center(child: Text('No proof found.')),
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
            color: AppColors.accent.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.verified, size: 40, color: AppColors.accent),
        ),
        const SizedBox(height: 12),
        Text('VERIFIED',
            style: AppTextStyles.h2.copyWith(color: AppColors.accent)),
        const SizedBox(height: 24),

        // Verifier Info
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (verifierImage != null)
              CircleAvatar(
                radius: 16,
                backgroundImage: NetworkImage(verifierImage),
                onBackgroundImageError: (_, __) {},
              )
            else
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary,
                child: Text(
                    verifierName.isNotEmpty
                        ? verifierName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(color: Colors.white)),
              ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Verified by',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary)),
                  Text(verifierName, style: AppTextStyles.bodyMedium),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Date Info (Record ID removed)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Date', style: AppTextStyles.bodySmall),
              Text(verifiedAt,
                  style: AppTextStyles.bodySmall
                      .copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}
