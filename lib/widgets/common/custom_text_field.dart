import 'package:flutter/material.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import 'package:flutter/services.dart';
import '../../utils/input_formatters.dart';
import '../../utils/validators.dart';

class CustomTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final int? maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final bool required;
  final Widget? prefix;
  final Widget? suffix;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final TextCapitalization textCapitalization;
  final String? Function(String?)? validator;
  final bool autoValidate;
  final List<TextInputFormatter>? inputFormatters;
  final IconData? icon;

  const CustomTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.maxLines = 1,
    this.maxLength,
    this.icon,
    this.keyboardType,
    this.required = false,
    this.prefix,
    this.suffix,
    this.obscureText = false,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
    this.autoValidate = false,
    this.inputFormatters,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  String? _errorText;

  @override
  void initState() {
    super.initState();
    if (widget.autoValidate && widget.controller != null) {
      widget.controller!.addListener(_validateField);
    }
  }

  @override
  void dispose() {
    if (widget.autoValidate && widget.controller != null) {
      widget.controller!.removeListener(_validateField);
    }
    super.dispose();
  }

  void _validateField() {
    if (widget.validator != null) {
      setState(() {
        _errorText = widget.validator!(widget.controller?.text);
      });
    }
  }

  List<TextInputFormatter> _getInputFormatters() {
    List<TextInputFormatter> formatters = [];

    // Add custom formatters first
    if (widget.inputFormatters != null) {
      formatters.addAll(widget.inputFormatters!);
    }

    // Add length limiter if maxLength is specified
    if (widget.maxLength != null) {
      formatters.add(LengthLimitingTextInputFormatter(widget.maxLength));
    }

    // Add formatters based on keyboard type
    if (widget.keyboardType == TextInputType.number) {
      formatters.add(FilteringTextInputFormatter.digitsOnly);
    } else if (widget.keyboardType ==
        const TextInputType.numberWithOptions(decimal: true)) {
      formatters.add(DecimalInputFormatter());
    } else if (widget.keyboardType == TextInputType.emailAddress) {
      // No special formatting for email
    } else if (widget.keyboardType == TextInputType.url) {
      // No special formatting for URL
    } else if (widget.maxLines == 1 &&
        widget.keyboardType != TextInputType.multiline) {
      // For single-line text fields (titles, names, etc.), capitalize words
      formatters.add(CapitalizeWordsFormatter());
    } else if ((widget.maxLines ?? 1) > 1) {
      // For multi-line fields, capitalize first letter only
      formatters.add(CapitalizeFirstLetterFormatter());
    }

    return formatters;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Row(
            children: [
              Text(
                widget.label!,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              if (widget.required)
                Text(
                  ' *',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.error,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          controller: widget.controller,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          keyboardType: widget.keyboardType,
          obscureText: widget.obscureText,
          onChanged: (value) {
            if (widget.autoValidate) {
              _validateField();
            }
            widget.onChanged?.call(value);
          },
          style: AppTextStyles.bodyMedium,
          textCapitalization: widget.textCapitalization,
          inputFormatters: _getInputFormatters(),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textTertiary,
            ),
            errorText: _errorText,
            prefixIcon: widget.prefix,
            suffixIcon: widget.suffix,
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.textPrimary),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.textPrimary),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.textPrimary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error, width: 2),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}
