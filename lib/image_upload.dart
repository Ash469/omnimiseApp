import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:omnimise/utils/colors.dart';
import 'package:omnimise/utils/text_styles.dart';


class LogoUploadSection extends StatefulWidget {
  final File? initialLogo; // ✅ CHANGE HERE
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
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _logoFile = widget.initialLogo; // ✅ FIXED
  }



  Future<void> _pickAndCropImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85, // compress
    );

    if (picked == null) return;

    // Crop image
    final CroppedFile? cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      compressQuality: 85,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Logo',
          lockAspectRatio: true,
        ),
        IOSUiSettings(
          title: 'Crop Logo',
          aspectRatioLockEnabled: true,
        ),
      ],
    );

    if (cropped == null) return;

    final file = File(cropped.path);

    // Size check (max 2MB)
    final sizeInMB = file.lengthSync() / (1024 * 1024);
    if (sizeInMB > 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image must be under 2MB')),
      );
      return;
    }

    setState(() => _logoFile = file);
    widget.onLogoSelected?.call(file);

  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            'Logo',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 12),

          Stack(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.divider, width: 3),
                  color: AppColors.lightGreen,
                ),
                child: _logoFile != null
                    ? ClipOval(
                  child: Image.file(
                    _logoFile!,
                    fit: BoxFit.cover,
                  ),
                )
                    : const Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 40,
                ),
              ),

              if (_logoFile != null)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: _pickAndCropImage,
            icon: const Icon(Icons.upload, size: 18),
            label: const Text('Choose file'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '300 x 300px recommended • Max 2MB • JPG, JPEG, PNG',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textTertiary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}