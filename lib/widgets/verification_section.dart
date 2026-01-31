import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../utils/validators.dart';
import 'common/custom_text_field.dart';
import 'common/user_search_field.dart';

enum VerificationType {
  OmnimiseUser,
  viaEmail,
}

class VerificationSection extends StatelessWidget {
  final VerificationType type;
  final TextEditingController? nameController;
  final TextEditingController? emailController;
  final Function(UserModel)? onUserSelected;

  const VerificationSection({
    super.key,
    required this.type,
    this.nameController,
    this.emailController,
    this.onUserSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (type == VerificationType.OmnimiseUser) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserSearchField(
            onUserSelected: (user) {
              if (onUserSelected != null) onUserSelected!(user);
            },
          ),
          const SizedBox(height: 12),
          Text(
            'We will send a verification request to this user or organization on Omnimise.',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    // viaEmail
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('VERIFIER NAME', style: AppTextStyles.label),
        const SizedBox(height: 8),
        CustomTextField(
          hint: 'Enter full name',
          controller: nameController,
          required: true,
          autoValidate: true,
          validator: (value) => Validators.validateRequired(value, 'Name'),
        ),
        const SizedBox(height: 16),
        Text('VERIFIER EMAIL', style: AppTextStyles.label),
        const SizedBox(height: 8),
        CustomTextField(
          hint: 'email@example.com',
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          autoValidate: true,
          validator: Validators.validateEmail,
        ),
        const SizedBox(height: 12),
        Text(
          'We will send a verification link via email.',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}
