import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../models/verification_request_model.dart';
import '../../providers/verification_provider.dart';

import '../../providers/theme_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../providers/service_providers.dart';
import '../../services/verification_service.dart';
import '../../widgets/common/custom_app_bar.dart';

class VerificationDetailScreen extends ConsumerStatefulWidget {
  final VerificationRequestModel? request;
  final String? requestId;
  final bool isOrgView;

  const VerificationDetailScreen({
    super.key,
    this.request,
    this.requestId,
    this.isOrgView = false,
  }) : assert(request != null || requestId != null);

  @override
  ConsumerState<VerificationDetailScreen> createState() =>
      _VerificationDetailScreenState();
}

class _VerificationDetailScreenState
    extends ConsumerState<VerificationDetailScreen> {
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _messageEditController = TextEditingController();
  bool _isEditingMessage = false;
  VerificationRequestModel? _loadedRequest;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.request == null && widget.requestId != null) {
      _loadRequest();
    } else if (widget.request != null) {
      _loadedRequest = widget.request;
      _setupInitialValues();
    }
  }

  Future<void> _loadRequest() async {
    setState(() => _isLoading = true);
    try {
      // Direct fetch by ID is more reliable for deep links
      final request =
          await VerificationService().getVerificationRequest(widget.requestId!);

      if (mounted) {
        setState(() {
          _loadedRequest = request;
          _isLoading = false;
        });
        _setupInitialValues();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading request details: $e')),
        );
      }
    }
  }

  void _setupInitialValues() {
    final currentUser = ref.read(currentUserProvider);
    final bool isOutgoing = _loadedRequest?.requesterId == currentUser?.id;
    final bool isPending = _loadedRequest?.status == VerificationStatus.pending;

    // Pre-fill message edit controller for outgoing requests
    if (isOutgoing && isPending && !widget.isOrgView) {
      _messageEditController.text = _loadedRequest?.message ?? '';
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    _messageEditController.dispose();
    super.dispose();
  }

  Widget _buildDividerRow(String label, String value,
      {bool isLongText = false}) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(height: 1, thickness: 0.5, color: Colors.white10),
        ),
        _DetailRow(label: label, value: value),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final isDark = ref.watch(themeProvider); // Kept for consistency
    final verificationState = ref.watch(verificationProvider);
    final currentUser = ref.watch(currentUserProvider);

    // FORCED DARK THEME VALUES
    const bgColor = Color(0xFF0A0F1C);
    const cardColor = Color(0xFF111827);
    const textColor = Colors.white;
    final subtextColor = Colors.grey.shade400;

    if (_isLoading || _loadedRequest == null) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: _isLoading
              ? const CircularProgressIndicator(color: AppColors.vibrantPurple)
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline,
                        size: 48, color: Colors.red.withOpacity(0.5)),
                    const SizedBox(height: 16),
                    Text(
                      'Request not found or failed to load',
                      style: GoogleFonts.outfit(color: subtextColor),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        // Navigate to main verification screen via provider
                        ref.read(navigationProvider.notifier).state = 1;
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.vibrantPurple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Go to Verification Board'),
                    ),
                  ],
                ),
        ),
      );
    }

    // Watch the request from provider to get live updates
    final request = [
      ...verificationState.incomingRequests,
      ...verificationState.outgoingRequests
    ].firstWhere(
      (r) => r.id == _loadedRequest?.id,
      orElse: () => _loadedRequest!,
    );

    final bool isOutgoing = request.requesterId == currentUser?.id;
    final bool isPending = request.status == VerificationStatus.pending;
    final bool showActions = (widget.isOrgView || !isOutgoing) && isPending;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(
        title: 'Request Details',
        showBackButton: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Profile Section
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF2D2D3D),
                          width: 1,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 48,
                        backgroundColor: const Color(0xFF1E293B),
                        backgroundImage: (isOutgoing
                                    ? request.verifierAvatar
                                    : request.requesterAvatar) !=
                                null
                            ? CachedNetworkImageProvider(isOutgoing
                                ? request.verifierAvatar!
                                : request.requesterAvatar!)
                            : null,
                        child: (isOutgoing
                                    ? request.verifierAvatar
                                    : request.requesterAvatar) ==
                                null
                            ? Text(
                                (isOutgoing
                                        ? (request.verifierNamePopulated ??
                                            request.verifierName ??
                                            request.verifierEmail ??
                                            'V')
                                        : (request.requesterName ?? 'U'))[0]
                                    .toUpperCase(),
                                style: GoogleFonts.outfit(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.vibrantPurple,
                                ),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isOutgoing
                          ? (request.verifierNamePopulated ??
                              request.verifierName ??
                              request.verifierEmail ??
                              'Verifier')
                          : (request.requesterName ?? 'Unknown User'),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    if (isOutgoing &&
                        request.verifierId == null &&
                        request.verifierEmail != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFA020F0).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFA020F0).withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          request.verifierEmail!,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFA020F0),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _StatusPill(status: request.status),

                    const SizedBox(height: 32),

                    // Details Section
                    const _SectionHeader(title: 'VERIFICATION DETAILS'),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white10,
                        ),
                      ),
                      child: Column(
                        children: [
                          _DetailRow(
                            label: 'Type',
                            value: request.itemType
                                .toString()
                                .split('.')
                                .last
                                .toUpperCase(),
                          ),
                          if (request.itemDetails != null) ...[
                            // --- Common / Shared Fields ---
                            if (request.itemDetails!['title'] != null)
                              _buildDividerRow(
                                  'Title', request.itemDetails!['title']),

                            // --- Education Fields ---
                            if (request.itemDetails!['school'] != null)
                              _buildDividerRow(
                                  'School', request.itemDetails!['school']),
                            if (request.itemDetails!['degree'] != null)
                              _buildDividerRow(
                                  'Degree', request.itemDetails!['degree']),
                            if (request.itemDetails!['fieldOfStudy'] != null)
                              _buildDividerRow('Field of Study',
                                  request.itemDetails!['fieldOfStudy']),
                            if (request.itemDetails!['grade'] != null)
                              _buildDividerRow(
                                  'Grade', request.itemDetails!['grade']),
                            if (request.itemDetails!['activities'] != null &&
                                request.itemDetails!['activities']
                                    .toString()
                                    .isNotEmpty)
                              _buildDividerRow(
                                  'Activities',
                                  request.itemDetails!['activities']
                                      .toString()),

                            // --- Experience Fields ---
                            if (request.itemDetails!['company'] != null)
                              _buildDividerRow(
                                  'Company', request.itemDetails!['company']),
                            if (request.itemDetails!['role'] != null)
                              _buildDividerRow(
                                  'Role', request.itemDetails!['role']),
                            if (request.itemDetails!['employmentType'] != null)
                              _buildDividerRow('Employment',
                                  request.itemDetails!['employmentType']),
                            if (request.itemDetails!['location'] != null)
                              _buildDividerRow(
                                  'Location', request.itemDetails!['location']),
                            if (request.itemDetails!['locationType'] != null)
                              _buildDividerRow('Location Type',
                                  request.itemDetails!['locationType']),

                            // --- Project Fields ---
                            if (request.itemDetails!['url'] != null &&
                                request.itemDetails!['url']
                                    .toString()
                                    .isNotEmpty)
                              _buildDividerRow(
                                  'URL', request.itemDetails!['url']),
                            if (request.itemDetails!['associatedWith'] !=
                                    null &&
                                request.itemDetails!['associatedWith']
                                    .toString()
                                    .isNotEmpty)
                              _buildDividerRow('Associated With',
                                  request.itemDetails!['associatedWith']),

                            // --- Dates ---
                            _buildDividerRow(
                                'Start Date',
                                '${request.itemDetails!['startMonth'] ?? ''} ${request.itemDetails!['startYear'] ?? ''}'
                                    .trim()),

                            if (request.itemDetails!['currentlyWorking'] ==
                                true)
                              _buildDividerRow('End Date', 'Present')
                            else if (request.itemDetails!['endMonth'] != null ||
                                request.itemDetails!['endYear'] != null)
                              _buildDividerRow(
                                  'End Date',
                                  '${request.itemDetails!['endMonth'] ?? ''} ${request.itemDetails!['endYear'] ?? ''}'
                                      .trim()),

                            // --- Description ---
                            if (request.itemDetails!['description'] != null &&
                                request.itemDetails!['description']
                                    .toString()
                                    .isNotEmpty)
                              _buildDividerRow('Description',
                                  request.itemDetails!['description'],
                                  isLongText: true),

                            // --- Skills ---
                            if (request.itemDetails!['skills'] != null &&
                                (request.itemDetails!['skills'] is List &&
                                    (request.itemDetails!['skills'] as List)
                                        .isNotEmpty))
                              _buildDividerRow(
                                  'Skills',
                                  (request.itemDetails!['skills'] as List)
                                      .join(', ')),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Message Section with Edit Option
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const _SectionHeader(title: 'MESSAGE'),
                        if (isOutgoing && isPending && !_isEditingMessage)
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _isEditingMessage = true;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Text(
                                'Edit',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.vibrantPurple,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white10,
                        ),
                      ),
                      child: _isEditingMessage
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                TextField(
                                  controller: _messageEditController,
                                  style: GoogleFonts.inter(
                                      fontSize: 14, color: textColor),
                                  maxLines: 3,
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          _isEditingMessage = false;
                                          _messageEditController.text =
                                              request.message;
                                        });
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.grey,
                                      ),
                                      child: const Text('Cancel'),
                                    ),
                                    const SizedBox(width: 8),
                                    TextButton(
                                      onPressed: () async {
                                        await ref
                                            .read(verificationProvider.notifier)
                                            .updateMessage(request.id,
                                                _messageEditController.text);
                                        setState(() {
                                          _isEditingMessage = false;
                                        });
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor:
                                            const Color(0xFF8C9E00),
                                      ),
                                      child: const Text('Save'),
                                    ),
                                  ],
                                ),
                              ],
                            )
                          : Text(
                              request.message.isNotEmpty
                                  ? request.message
                                  : 'No message provided.',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: subtextColor,
                                height: 1.5,
                              ),
                            ),
                    ),

                    if (request.documentUrl != null) ...[
                      const SizedBox(height: 24),
                      const _SectionHeader(title: 'ATTACHMENT'),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: cardColor,
                            border: Border.all(
                              color: Colors.white10,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              CachedNetworkImage(
                                imageUrl: request.documentUrl!,
                                fit: BoxFit.cover,
                                progressIndicatorBuilder:
                                    (context, url, downloadProgress) =>
                                        Container(
                                  height: 200,
                                  color: cardColor,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      value: downloadProgress.progress,
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                              AppColors.vibrantPurple),
                                    ),
                                  ),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  height: 100,
                                  color: cardColor,
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.broken_image_outlined,
                                            color: Colors.grey),
                                        const SizedBox(height: 4),
                                        Text('Failed to load image',
                                            style: TextStyle(
                                                color: subtextColor,
                                                fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () async {
                                    final uri = Uri.parse(request.documentUrl!);
                                    try {
                                      // Directly try to launch. LaunchMode.externalApplication
                                      // handles delegation to the browser/other apps.
                                      if (!await launchUrl(uri,
                                          mode:
                                              LaunchMode.externalApplication)) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content:
                                                  Text('Could not open Media'),
                                            ),
                                          );
                                        }
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content:
                                                Text('Error opening Media: $e'),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.open_in_new_rounded,
                                            size: 14, color: subtextColor),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Open Full Size',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: subtextColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    // Bottom spacing
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            // Actions
            if (showActions)
              Container(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1623),
                  border: const Border(
                    top: BorderSide(
                      color: Colors.white10,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    )
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _noteController,
                      decoration: InputDecoration(
                        hintText: 'Add an optional note...',
                        hintStyle: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.white10,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.white10,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.vibrantPurple,
                          ),
                        ),
                        filled: true,
                        fillColor: const Color(0xFF1A2234),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                      ),
                      style: TextStyle(color: textColor, fontSize: 14),
                      maxLines: 2,
                      minLines: 1,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _PageActionButton(
                            label: 'Decline',
                            onTap: () async {
                              final notifier =
                                  ref.read(verificationProvider.notifier);
                              final note = _noteController.text;

                              await notifier.denyRequest(request.id,
                                  remarks: note);
                              if (context.mounted) Navigator.pop(context);
                            },
                            isPrimary: false,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PageActionButton(
                            label: 'Approve',
                            onTap: () async {
                              final notifier =
                                  ref.read(verificationProvider.notifier);
                              final note = _noteController.text;

                              await notifier.approveRequest(request.id,
                                  remarks: note);
                              if (context.mounted) Navigator.pop(context);
                            },
                            isPrimary: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: GoogleFonts.outfit(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF8C9E00), // Calm Darker Yellow
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final VerificationStatus status;

  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String text;

    switch (status) {
      case VerificationStatus.approved:
        bg = const Color(0xFF8C9E00).withOpacity(0.15);
        fg = const Color(0xFF8C9E00);
        text = 'Verified';
        break;
      case VerificationStatus.rejected:
        bg = Colors.red.withOpacity(0.15);
        fg = Colors.red;
        text = 'Rejected';
        break;
      case VerificationStatus.pending:
        bg = Colors.orange.withOpacity(0.15);
        fg = Colors.orange;
        text = 'Pending';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: fg.withOpacity(0.3)),
      ),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: fg,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[400],
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _PageActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  const _PageActionButton({
    required this.label,
    required this.onTap,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isPrimary ? const Color(0xFF8C9E00) : const Color(0xFF1E293B);

    final textColor = isPrimary ? const Color(0xFF0A0F1C) : Colors.white;

    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: textColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: isPrimary
                ? BorderSide.none
                : const BorderSide(color: Colors.white10),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
