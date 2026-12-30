import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yumly/core/utils/Fonts.dart';

import '../utils/Colors.dart';

/// Text field of the app. Password fields get a show/hide button.
class AppTextField extends StatefulWidget {
  final String hintText;
  final IconData prefixIcon;
  final IconData? suffixIcon;
  final bool obscureText;
  final String? errorText;
  final TextInputType keyboardType;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSuffixTap;
  final TextEditingController? controller;
  final int? maxLength;

  const AppTextField({
    super.key,
    required this.hintText,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.errorText,
    this.keyboardType = TextInputType.text,
    this.onChanged,
    this.onSuffixTap,
    this.controller,
    this.maxLength,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _isTextHidden = widget.obscureText;

  /// Shows or hides the typed password.
  void _toggleTextVisibility() {
    setState(() => _isTextHidden = !_isTextHidden);
    widget.onSuffixTap?.call();
  }

  /// Builds the show/hide button for password fields, else the plain icon.
  Widget? _buildSuffixIcon() {
    if (widget.obscureText) {
      return IconButton(
        tooltip: _isTextHidden ? 'Show password' : 'Hide password',
        onPressed: _toggleTextVisibility,
        icon: Icon(
          _isTextHidden
              ? Icons.remove_red_eye_rounded
              : Icons.visibility_off_rounded,
          color: AppColors.textSecondary,
        ),
      );
    }

    if (widget.suffixIcon == null) return null;

    return GestureDetector(
      onTap: widget.onSuffixTap,
      child: Icon(widget.suffixIcon, color: AppColors.textSecondary),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _isTextHidden,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.keyboardType == TextInputType.number
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      onChanged: widget.onChanged,
      maxLength: widget.maxLength,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: Fonts.regular,
        color: AppColors.textPrimary,
        fontFamily: Fonts.fontFamilyLexend,
      ),
      buildCounter:
          (
            BuildContext context, {
            required int currentLength,
            required bool isFocused,
            required int? maxLength,
          }) {
            return null; // Hides the counter
          },
      decoration: InputDecoration(
        hintText: widget.hintText,
        errorText: widget.errorText == "" ? null : widget.errorText,
        errorMaxLines: 3,

        filled: true,
        fillColor: Colors.white,
        errorStyle: TextStyle(
          color: AppColors.red,
          fontWeight: Fonts.regular,
          fontFamily: Fonts.fontFamilyLexend,
        ),
        hintStyle: TextStyle(
          fontSize: 16.sp,
          fontWeight: Fonts.regular,
          color: AppColors.textSecondary,
          fontFamily: Fonts.fontFamilyLexend,
        ),
        hintMaxLines: 2,
        contentPadding: EdgeInsets.symmetric(
          vertical: 18.h,
          horizontal: 12.w,
        ),
        prefixIcon: Icon(widget.prefixIcon, color: AppColors.textSecondary),
        suffixIcon: _buildSuffixIcon(),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.lightGrey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.lightGrey),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.red),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.greyText, width: 2),
        ),
      ),
    );
  }
}
