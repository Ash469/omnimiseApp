import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';

class LogoUploadSection extends StatefulWidget {
  final File? initialLogo;
  final Function(File file)? onLogoSelected;

  const LogoUploadSection({
    super.key,
    this.initialLogo,
    this.onLogoSelected,
  });

  @override
  State<LogoUploadSection> createState() => _LogoUploadSectionState();
}

class _LogoUploadSectionState extends State<LogoUploadSection> {
  File? _logoFile;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _logoFile = widget.initialLogo;
  }

  Future<void> _pickAndCropImage() async {
    setState(() => _isLoading = true);

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg'],
      );

      if (result == null || result.files.single.path == null) {
        setState(() => _isLoading = false);
        return;
      }

      final file = File(result.files.single.path!);

      // Check file size (max 2MB)
      final sizeInMB = file.lengthSync() / (1024 * 1024);
      if (sizeInMB > 2) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Image must be under 2MB'),
            backgroundColor: AppColors.error,
          ),
        );
        setState(() => _isLoading = false);
        return;
      }

      // Crop the image
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: file.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Logo',
            toolbarColor: AppColors.lightBackground,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Crop Logo',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
          ),
        ],
      );

      if (croppedFile != null) {
        final croppedFileAsFile = File(croppedFile.path);
        setState(() {
          _logoFile = croppedFileAsFile;
          _isLoading = false;
        });
        widget.onLogoSelected?.call(croppedFileAsFile);
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting image: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const isDark = true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(
              'Organization Logo',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkText : AppColors.lightText,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.star, size: 10, color: AppColors.error),
          ],
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _isLoading ? null : _pickAndCropImage,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(
              minHeight: 120,
              maxHeight: 160,
            ),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkBackground
                  : AppColors.primary.withOpacity(0.03),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.darkBorder, // 👈 simple border
                width: 1.5,
              ),
            ),
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.lightBackground,
                    ),
                  )
                : _logoFile == null
                    ? _buildUploadPrompt(isDark)
                    : _buildLogoPreview(isDark),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '300 x 300px recommended • Max 2MB • JPG, PNG',
          style: AppTextStyles.caption.copyWith(
            color:
                isDark ? AppColors.darkTextSecondary : AppColors.textTertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildUploadPrompt(bool isDark) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.lightBackground.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.add_photo_alternate_outlined,
            size: 32,
            color: AppColors.lightBackground,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Upload Logo',
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkText : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Click to browse files',
          style: AppTextStyles.bodySmall.copyWith(
            color:
                isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildLogoPreview(bool isDark) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.lightBackground,
              width: 2,
            ),
          ),
          child: ClipOval(
            child: Image.file(_logoFile!, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 14, color: AppColors.lightBackground),
            const SizedBox(width: 6),
            Text(
              'Logo uploaded',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.lightBackground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Tap to change',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.lightBackground,
          ),
        ),
      ],
    );
  }
}

// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:image_cropper/image_cropper.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:omnimise/utils/colors.dart';
// import 'package:omnimise/utils/text_styles.dart';
//
//
// class LogoUploadSection extends StatefulWidget {
//   final File? initialLogo;
//   final Function(File file)? onLogoSelected;

//
//   const LogoUploadSection({
//     super.key,
//     this.initialLogo,
//     this.onLogoSelected,
//   });
//
//   @override
//   State<LogoUploadSection> createState() => _LogoUploadSectionState();
// }
//
// class _LogoUploadSectionState extends State<LogoUploadSection> {
//   File? _logoFile;
//   final ImagePicker _picker = ImagePicker();
//
//   @override
//   void initState() {
//     super.initState();
//     _logoFile = widget.initialLogo;
//   }
//
//   Future<void> _pickImage() async {
//     final XFile? picked = await _picker.pickImage(
//       source: ImageSource.gallery,
//       imageQuality: 85,
//     );
//
//     if (picked == null) return;
//
//     final file = File(picked.path);
//
//     final sizeInMB = file.lengthSync() / (1024 * 1024);
//     if (sizeInMB > 2) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Image must be under 2MB')),
//       );
//       return;
//     }
//
//     setState(() => _logoFile = file);
//     widget.onLogoSelected?.call(file);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//       ),
//       child: Column(
//         children: [
//           Text(
//             'Logo',
//             style: AppTextStyles.bodyMedium.copyWith(
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//
//           const SizedBox(height: 12),
//
//           Stack(
//             children: [
//               Container(
//                 width: 100,
//                 height: 100,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   border: Border.all(color: AppColors.divider, width: 3),
//                   color: AppColors.lightGreen,
//                 ),
//                 child: _logoFile != null
//                     ? ClipOval(
//                   child: Image.file(_logoFile!, fit: BoxFit.cover),
//                 )
//                     : const Icon(Icons.add_photo_alternate_outlined, size: 40),
//               ),
//
//               if (_logoFile != null)
//                 Positioned(
//                   bottom: 0,
//                   right: 0,
//                   child: Container(
//                     width: 28,
//                     height: 28,
//                     decoration: BoxDecoration(
//                       color: AppColors.primary,
//                       shape: BoxShape.circle,
//                       border: Border.all(color: Colors.white, width: 2),
//                     ),
//                     child: const Icon(Icons.check, size: 16, color: Colors.white),
//                   ),
//                 ),
//             ],
//           ),
//
//           const SizedBox(height: 12),
//
//           ElevatedButton.icon(
//             onPressed: _pickImage,
//             icon: const Icon(Icons.upload, size: 18),
//             label: const Text('Choose file'),
//           ),
//
//           const SizedBox(height: 8),
//
//           Text(
//             '300 x 300px recommended • Max 2MB • JPG, PNG',
//             style: AppTextStyles.caption,
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }
// }
//
