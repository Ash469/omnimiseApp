import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/colors.dart';
import 'package:image_cropper/image_cropper.dart';

class DocumentUpload extends StatefulWidget {
  final Function(File)? onFileSelected;
  const DocumentUpload({super.key, this.onFileSelected});

  @override
  State<DocumentUpload> createState() => _DocumentUploadState();
}

class _DocumentUploadState extends State<DocumentUpload> {
  File? _selectedFile;
  String? _fileName;
  bool _isHovering = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf'],
    );

    if (result == null || result.files.single.path == null) return;

    File file = File(result.files.single.path!);
    final name = result.files.single.name.toLowerCase();

    final isImage =
        name.endsWith('.png') || name.endsWith('.jpg') || name.endsWith('.jpeg');

    // 🖼️ Crop only if image
    if (isImage) {
      final cropped = await ImageCropper().cropImage(
        sourcePath: file.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Document',
            toolbarColor: AppColors.background,
            toolbarWidgetColor: Colors.white,
            lockAspectRatio: false,
          ),
          IOSUiSettings(
            title: 'Crop Document',
          ),
        ],
      );


      if (cropped == null) return; // user cancelled crop
      file = File(cropped.path);
    }

    setState(() {
      _selectedFile = file;
      _fileName = result.files.single.name;
    });

    widget.onFileSelected?.call(file);
  }


  bool get _isImage {
    if (_fileName == null) return false;
    return _fileName!.endsWith('.png') ||
        _fileName!.endsWith('.jpg') ||
        _fileName!.endsWith('.jpeg');
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: _pickFile,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isHovering
                  ? AppColors.accent
                  : AppColors.textSecondary.withOpacity(0.5),
              width: 2,
              style: BorderStyle.solid,
            ),
          ),
          child: _selectedFile == null
              ? _buildUploadPrompt()
              : _buildFilePreview(),
        ),
      ),
    );
  }

  Widget _buildUploadPrompt() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.upload_file_rounded,
          size: 48,
          color: _isHovering ? AppColors.accent : AppColors.textSecondary,
        ),
        const SizedBox(height: 16),
        Text(
          'UPLOAD PROOF',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _isHovering ? AppColors.accent : AppColors.textSecondary,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Click to upload document',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'PDF, JPG or PNG (max. 8MB)',
          style: GoogleFonts.inter(
            fontSize: 12,
            color: AppColors.textSecondary.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildFilePreview() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Preview
        if (_isImage)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              _selectedFile!,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.textSecondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.picture_as_pdf_rounded,
              size: 64,
              color: AppColors.textPrimary,
            ),
          ),

        const SizedBox(height: 16),

        // File name
        Text(
          _fileName ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),

        const SizedBox(height: 12),

        // Actions
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: _pickFile,
              icon: const Icon(Icons.swap_horiz_rounded, size: 18),
              label: const Text('Change'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.textPrimary,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}