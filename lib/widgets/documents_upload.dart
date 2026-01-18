import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';

class DocumentUpload extends StatefulWidget {
  const DocumentUpload({super.key});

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
                ? _uploadPlaceholder()
                : _filePreview(),
          ),
        ),
      ),
    );
  }

  Widget _uploadPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary.withOpacity(0.15),
          ),
          child: const Icon(
            Icons.cloud_upload_outlined,
            color: AppColors.primary,
            size: 32,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Upload Degree / Transcript',
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'PDF, JPG or PNG (max. 5MB)',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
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
