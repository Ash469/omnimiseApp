import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';

class DocumentUpload extends StatefulWidget {
  final Function(File)? onFileSelected;
  const DocumentUpload({super.key, this.onFileSelected});

  @override
  State<DocumentUpload> createState() => _DocumentUploadState();
}

class _DocumentUploadState extends State<DocumentUpload> {
  File? _selectedFile;
  String? _fileName;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _fileName = result.files.single.name;
      });
      if (widget.onFileSelected != null) {
        widget.onFileSelected!(_selectedFile!);
      }
    }
  }

  bool get _isImage {
    if (_fileName == null) return false;
    return _fileName!.endsWith('.png') ||
        _fileName!.endsWith('.jpg') ||
        _fileName!.endsWith('.jpeg');
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _pickFile,
      child: SizedBox(
        width: double.infinity,
        child: DottedBorder(
          options: RoundedRectDottedBorderOptions(
            radius: const Radius.circular(16),
            color: AppColors.primary.withOpacity(0.4),
            strokeWidth: 1.5,
            dashPattern: const [6, 4],
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(16),
            ),
            child: _selectedFile == null
                ? _buildAuroraDocumentUpload()
                : _filePreview(),
          ),
        ),
      ),
    );
  }

  Widget _buildAuroraDocumentUpload() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFBBECE8).withOpacity(0.5),
            const Color(0xFFB9F4E9).withOpacity(0.5),
          ],
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: Colors.white.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.cloud_upload_rounded,
              size: 40,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Upload Degree / Transcript',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'PDF, JPG or PNG (max. 8MB)',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filePreview() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_isImage)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              _selectedFile!,
              height: 140,
              fit: BoxFit.cover,
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.picture_as_pdf,
              size: 48,
              color: AppColors.primary,
            ),
          ),
        const SizedBox(height: 12),
        Text(
          _fileName ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tap to change file',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

// import 'package:dotted_border/dotted_border.dart';
// import 'package:flutter/material.dart';
// import '../utils/colors.dart';
// import '../utils/text_styles.dart';
//
// class DocumentUpload extends StatelessWidget {
//   const DocumentUpload({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: double.infinity, // ✅ FULL WIDTH
//       child: DottedBorder(
//         options: RoundedRectDottedBorderOptions(
//           radius: const Radius.circular(16),
//           color: AppColors.primary.withOpacity(0.4),
//           strokeWidth: 1.5,
//           dashPattern: const [6, 4],
//         ),
//         child: Container(
//           width: double.infinity, // ✅ IMPORTANT
//           padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
//           decoration: BoxDecoration(
//             color: AppColors.lightGreen,
//             borderRadius: BorderRadius.circular(16),
//           ),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               // Icon
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: AppColors.primary.withOpacity(0.15),
//                 ),
//                 child: const Icon(
//                   Icons.cloud_upload_outlined,
//                   color: AppColors.primary,
//                   size: 32,
//                 ),
//               ),
//
//               const SizedBox(height: 12),
//
//               Text(
//                 'Upload Degree/Transcript',
//                 style: AppTextStyles.bodyMedium.copyWith(
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//
//               const SizedBox(height: 4),
//
//               Text(
//                 'PDF, JPG or PNG (max. 5MB)',
//                 style: AppTextStyles.bodySmall.copyWith(
//                   color: AppColors.textSecondary,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
