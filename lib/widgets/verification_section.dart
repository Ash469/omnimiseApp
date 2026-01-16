import 'package:flutter/material.dart';

import '../utils/colors.dart';
import '../utils/text_styles.dart';
import 'common/custom_text_field.dart';


enum VerificationType {
  adminPeer,
  institute,
  colleague,
  hr,
  manager,
  organization,
}

class _VerificationConfig {
  final bool showName;
  final String? nameLabel;
  final String emailLabel;
  final String emailHint;
  final String? helperText;

  _VerificationConfig({
    required this.showName,
    this.nameLabel,
    required this.emailLabel,
    required this.emailHint,
    this.helperText,
  });
}


_VerificationConfig _config(VerificationType type) {
  switch (type) {
    case VerificationType.adminPeer:
      return _VerificationConfig(
        showName: true,
        nameLabel: 'PEER / ADMIN NAME',
        emailLabel: 'PEER / ADMIN EMAIL',
        emailHint: 'email@university.edu',
        helperText:
        'We will send a verification link to your peer or administrator.',
      );

    case VerificationType.institute:
      return _VerificationConfig(
        showName: false,
        emailLabel: 'INSTITUTE EMAIL',
        emailHint: 'email@university.edu',
        helperText:
        'We will send a verification link to your Institution.',
      );

    case VerificationType.colleague:
      return _VerificationConfig(
        showName: true,
        nameLabel: 'COLLEAGUE FULL NAME',
        emailLabel: 'PROFESSIONAL EMAIL ADDRESS',
        emailHint: 'email@company.com',
        helperText:
        'We will send a verification request to your colleague.',
      );

    case VerificationType.hr:
      return _VerificationConfig(
        showName: false,
        emailLabel: 'HR / COMPANY EMAIL',
        emailHint: 'hr@company.com',
        helperText: 'Official company HR email for verification.',
      );

    case VerificationType.manager:
      return _VerificationConfig(
        showName: true,
        nameLabel: 'MANAGER / LEAD NAME',
        emailLabel: 'WORK EMAIL ADDRESS',
        emailHint: 'email@company.com',
      );

    case VerificationType.organization:
      return _VerificationConfig(
        showName: false,
        emailLabel: 'LINK HR EMAIL',
        emailHint: 'Official company / institution',
      );
  }
}

class VerificationSection extends StatelessWidget {
  final VerificationType type;
  final TextEditingController? nameController;
  final TextEditingController emailController;

  const VerificationSection({
    super.key,
    required this.type,
    this.nameController,
    required this.emailController,
  });

  @override
  Widget build(BuildContext context) {
    final config = _config(type);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (config.showName) ...[
          Text(config.nameLabel!, style: AppTextStyles.label),
          const SizedBox(height: 8),
          CustomTextField(
            hint: 'Enter full name',
            controller: nameController,
          ),
          const SizedBox(height: 16),
        ],

        Text(config.emailLabel, style: AppTextStyles.label),
        const SizedBox(height: 8),
        CustomTextField(
          hint: config.emailHint,
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
        ),

        if (config.helperText != null) ...[
          const SizedBox(height: 12),
          Text(
            config.helperText!,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }
}
