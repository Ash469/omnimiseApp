import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/achievement_model.dart';
import '../../models/certification_model.dart';
import '../../models/education_model.dart';
import '../../models/experience_model.dart';
import '../../models/project_model.dart';
import '../../models/post_model.dart';
import '../../services/verification_service.dart';
import '../../widgets/common/proof_dialog.dart';
import '../proof_certificate_widget.dart';

class ItemDetailDialog extends StatefulWidget {
  final dynamic item;

  const ItemDetailDialog({super.key, required this.item});

  @override
  State<ItemDetailDialog> createState() => _ItemDetailDialogState();
}

class _ItemDetailDialogState extends State<ItemDetailDialog> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    // ... logic to extract isVerified and itemId ...
    bool isVerified = false;
    String? itemId;
    final item = widget.item;

    if (item is ExperienceModel) {
      isVerified = item.verificationStatus == 'verified' ||
          item.verificationStatus == 'approved';
      itemId = item.id;
    } else if (item is ProjectModel) {
      isVerified = item.verificationStatus == 'verified' ||
          item.verificationStatus == 'approved';
      itemId = item.id;
    } else if (item is EducationModel) {
      isVerified = item.verificationStatus == 'verified' ||
          item.verificationStatus == 'approved';
      itemId = item.id;
    } else if (item is AchievementModel) {
      isVerified = item.verificationStatus == 'verified' ||
          item.verificationStatus == 'approved';
      itemId = item.id;
    }else if (item is CertificationModel) {
      isVerified = item.verificationStatus == 'verified' ||
          item.verificationStatus == 'approved';
      itemId = item.id;
    }

    return Dialog(
      backgroundColor: const Color(0xFF0A0F1C),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Image
                SizedBox(
                  height: 200,
                  child: ClipRRect(
                    borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                    child: _buildDetailImage(item),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        _getItemTitle(item),
                        style: GoogleFonts.merriweather(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (_getItemSubtitle(item).isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          _getItemSubtitle(item),
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: const Color(0xFFDFFF00),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Meta Information (Date, Location, Type, etc.)
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          _buildIconText(
                            Icons.calendar_today_rounded,
                            _getItemDateRange(item),
                          ),
                          if (_getLocation(item) != null)
                            _buildIconText(
                              Icons.location_on_outlined,
                              _getLocation(item)!,
                            ),
                          if (_getUpdateInfo(item) != null)
                            _buildIconText(
                              Icons.info_outline,
                              _getUpdateInfo(item)!,
                            ),
                          if (_getRoleTag(item) != null)
                            _buildIconText(
                              Icons.label_outline,
                              _getRoleTag(item)!,
                            ),
                        ],
                      ),

                      if (item is! PostModel) ...[
                        // Verification Status Badge (if not verified or just always show)
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _isVerified(item)
                                ? const Color(0xFF00FF94).withOpacity(0.1)
                                : Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _isVerified(item)
                                  ? const Color(0xFF00FF94).withOpacity(0.5)
                                  : Colors.white24,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isVerified(item)
                                    ? Icons.verified
                                    : Icons.verified_outlined,
                                size: 14,
                                color: _isVerified(item)
                                    ? const Color(0xFF00FF94)
                                    : Colors.white54,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _isVerified(item) ? "Verified" : "Unverified",
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: _isVerified(item)
                                      ? const Color(0xFF00FF94)
                                      : Colors.white54,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      // Overview
                      if (_getItemDescription(item).isNotEmpty) ...[
                        Text(
                          "Overview",
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _getItemDescription(item),
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            height: 1.6,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],

                      // Key Skills
                      if (_getItemSkills(item).isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          "Key Skills",
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _getItemSkills(item).map((skill) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                skill,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: const Color(0xFFDFFF00),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],

                      // Associated With
                      if (_getItemAssociatedWith(item) != null &&
                          _getItemAssociatedWith(item)!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          "Associated With",
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getItemAssociatedWith(item)!,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],

                      // Activities (for Education)
                      if (_getItemActivities(item).isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          "Activities & Societies",
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getItemActivities(item),
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            height: 1.6,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],

                      // Contributors (for Projects)
                      if (_getItemContributors(item).isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          "Contributors",
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          children:
                          _getItemContributors(item).map((contributor) {
                            return Padding(
                              padding:
                              const EdgeInsets.only(right: 8, bottom: 8),
                              child: Text(
                                contributor,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],

                      // Visit Live Project Button
                      if (_getItemUrl(item) != null &&
                          _getItemUrl(item)!.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: TextButton.icon(
                            onPressed: () {
                              _launchUrl(_getItemUrl(item)!);
                            },
                            icon: const Icon(Icons.arrow_outward_rounded,
                                size: 16, color: Colors.black),
                            label: Text(
                              "Visit Live",
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFFDFFF00), // Lime
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],

                      if (isVerified && itemId != null) ...[
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _showProof(context, itemId!),
                            icon: const Icon(Icons.verified_user_rounded,
                                size: 18, color: Color(0xFF00FF94)),
                            label: Text("View Verification Proof",
                                style: GoogleFonts.inter(
                                    color: const Color(0xFF00FF94))),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(color: Color(0xFF00FF94)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showProof(BuildContext context, String itemId) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => const Center(child: CircularProgressIndicator()),
      );

      final verificationService = VerificationService();
      final record = await verificationService.getVerificationProof(itemId);

      if (context.mounted) {
        Navigator.pop(context); // Close loading
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (c) => ProofCertificateWidget(record: record),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load proof: $e')),
        );
      }
    }
  }

  Widget _buildDetailImage(dynamic item) {
    if (item is PostModel && item.media.length > 1) {
      return Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView.builder(
            itemCount: item.media.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return CachedNetworkImage(
                imageUrl: item.media[index],
                fit: BoxFit.contain, // Keep contain as per previous request
                errorWidget: (_, __, ___) => Container(
                  color: Colors.white.withOpacity(0.05),
                  child: const Icon(Icons.image_not_supported,
                      color: Colors.white24),
                ),
                placeholder: (_, __) => Container(color: Colors.white10),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: item.media.asMap().entries.map((entry) {
                return Container(
                  width: 6.0,
                  height: 6.0,
                  margin: const EdgeInsets.symmetric(horizontal: 3.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == entry.key
                        ? const Color(0xFFDFFF00)
                        : Colors.white.withOpacity(0.3),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    }

    String? imageUrl;
    if (item is ProjectModel) {
      imageUrl = item.image ?? (item.media.isNotEmpty ? item.media[0] : null);
    } else if (item is ExperienceModel) {
      imageUrl = item.media.isNotEmpty ? item.media[0] : item.logo;
    } else if (item is EducationModel) {
      imageUrl = item.media.isNotEmpty ? item.media[0] : item.logo;
    } else if (item is AchievementModel) {
      imageUrl = item.media.isNotEmpty ? item.media[0] : null;
    } else if (item is CertificationModel) { // ⬅️ ADD THIS
      imageUrl = item.media.isNotEmpty ? item.media[0] : null;
    } else if (item is PostModel) {
      imageUrl = item.imageUrl;
    }

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.contain,
        errorWidget: (_, __, ___) => Container(
          color: Colors.white.withOpacity(0.05),
          child: const Icon(Icons.image_not_supported, color: Colors.white24),
        ),
        placeholder: (_, __) => Container(color: Colors.white10),
      );
    }
    return Container(
      color: Colors.white.withOpacity(0.05),
      child: const Icon(Icons.image, size: 48, color: Colors.white24),
    );
  }

  String _getItemTitle(dynamic item) {
    if (item is ProjectModel) return item.title;
    if (item is ExperienceModel) return item.title;
    if (item is EducationModel) {
      String title = item.degree ?? 'Degree';
      if (item.fieldOfStudy != null && item.fieldOfStudy!.isNotEmpty) {
        title += " in ${item.fieldOfStudy}";
      }
      return title;
    }
    if (item is PostModel) return "Post";
    if (item is AchievementModel) return item.title;
    if (item is CertificationModel) return item.title;
    return '';
  }

  String _getItemDateRange(dynamic item) {
    String formatDate(String? month, String? year) {
      if (year == null || year.isEmpty) return '';
      return "${month ?? ''} $year".trim();
    }

    if (item is ProjectModel) {
      String start = formatDate(item.startMonth, item.startYear);
      String end = item.currentlyWorking
          ? 'Present'
          : formatDate(item.endMonth, item.endYear);
      return "$start - $end";
    }
    if (item is ExperienceModel) {
      String start = formatDate(item.startMonth, item.startYear);
      String end = item.currentlyWorking
          ? 'Present'
          : formatDate(item.endMonth, item.endYear);
      return "$start - $end";
    }
    if (item is EducationModel) {
      String start = formatDate(item.startMonth, item.startYear);
      String end = formatDate(item.endMonth, item.endYear);
      if (end.isEmpty)
        end =
        'Present'; // Or 'N/A', assuming education might be ongoing if end is missing
      return "$start - $end";
    }
    if (item is PostModel) {
      return "${item.createdAt.day}/${item.createdAt.month}/${item.createdAt.year}";
    }
    if (item is AchievementModel) {
      if (item.issueDate != null && item.issueDate!.isNotEmpty) {
        return item.issueDate!;
      }
      return formatDate(item.issueMonth, item.issueYear);
    }
    if (item is CertificationModel) {  // ⬅️ ADD THIS
      if (item.issueYear != null && item.issueYear!.isNotEmpty) {
        return item.issueYear!;
      }
      return formatDate(item.issueMonth, item.issueYear);
    }
    return '';
  }

  String _getItemDescription(dynamic item) {
    if (item is ProjectModel) return item.description ?? '';
    if (item is ExperienceModel) return item.description ?? '';
    if (item is AchievementModel) return item.description ?? '';
    if (item is CertificationModel) return item.description ?? '';
    if (item is PostModel) return '';
    return '';
  }

  List<String> _getItemSkills(dynamic item) {
    if (item is ProjectModel) return item.skills;
    if (item is ExperienceModel) return item.skills;
    return [];
  }

  String? _getItemAssociatedWith(dynamic item) {
    if (item is ProjectModel) return item.associatedWith;
    return null;
  }

  List<String> _getItemContributors(dynamic item) {
    if (item is ProjectModel) return item.contributors;
    return [];
  }

  String? _getItemUrl(dynamic item) {
    if (item is ProjectModel) return item.url;
    if (item is AchievementModel) return item.url;
    if (item is CertificationModel) return item.url;
    return null;
  }


  bool _isVerified(dynamic item) {
    if (item is ExperienceModel) {
      return item.verificationStatus == 'verified' ||
          item.verificationStatus == 'approved';
    }
    if (item is ProjectModel) {
      return item.verificationStatus == 'verified' ||
          item.verificationStatus == 'approved';
    }
    if (item is EducationModel) {
      return item.verificationStatus == 'verified' ||
          item.verificationStatus == 'approved';
    }
    if (item is AchievementModel) {
      return item.verificationStatus == 'verified' ||
          item.verificationStatus == 'approved';
    }
    if (item is CertificationModel) {
      return item.verificationStatus == 'verified' ||
          item.verificationStatus == 'approved';
    }
    return false;
  }

  Widget _buildIconText(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white54),
        const SizedBox(width: 6),
        Text(
          text,
          style: GoogleFonts.spaceMono(
            fontSize: 12,
            color: Colors.white54,
          ),
        ),
      ],
    );
  }

  String _getItemSubtitle(dynamic item) {
    if (item is ExperienceModel) return item.company;
    if (item is EducationModel) return item.school;
    if (item is AchievementModel) return item.issuer;
    if (item is CertificationModel) return item.issuer;
    return '';
  }

  String? _getLocation(dynamic item) {
    if (item is ExperienceModel) {
      final parts = [item.location, item.locationType, item.employmentType]
          .where((e) => e != null && e.isNotEmpty)
          .toList();
      if (parts.isEmpty) return null;
      return parts.join(" • ");
    }
    return null;
  }

  String? _getUpdateInfo(dynamic item) {
    // Only showing grade here as an example for extra info
    if (item is EducationModel &&
        item.grade != null &&
        item.grade!.isNotEmpty) {
      return "Grade: ${item.grade}";
    }
    return null;
  }

  String _getItemActivities(dynamic item) {
    if (item is EducationModel) return item.activities ?? '';
    return '';
  }

  String? _getRoleTag(dynamic item) {
    if (item is ExperienceModel) return item.roleTag;
    if (item is EducationModel) return item.roleTag;
    if (item is ProjectModel) return item.roleTag;
    return null;
  }

  Future<void> _launchUrl(String urlString) async {
    if (urlString.isEmpty) return;
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      // Silently fail if context is not available
      debugPrint('Could not launch $urlString');
    }
  }
}