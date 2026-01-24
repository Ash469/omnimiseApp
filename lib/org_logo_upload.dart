import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:omnimise/utils/colors.dart';
import 'package:omnimise/utils/text_styles.dart';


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
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _logoFile = widget.initialLogo;
  }

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (picked == null) return;

    final file = File(picked.path);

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
                  child: Image.file(_logoFile!, fit: BoxFit.cover),
                )
                    : const Icon(Icons.add_photo_alternate_outlined, size: 40),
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
                    child: const Icon(Icons.check, size: 16, color: Colors.white),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.upload, size: 18),
            label: const Text('Choose file'),
          ),

          const SizedBox(height: 8),

          Text(
            '300 x 300px recommended • Max 2MB • JPG, PNG',
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

