import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/Colors.dart';
import '../../../../core/utils/Fonts.dart';
import '../../../../core/widgets/CustomButton.dart';
import '../../../../core/widgets/CustomText.dart';
import '../../../../core/widgets/CustomTextField.dart';
import '../../data/login_repository.dart';
import '../providers/signup_provider.dart';

/// Demo password reset. Without a backend there is no OTP check, so only the
/// registered phone number is needed.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  String _number = '';
  String _password = '';
  String _confirmPassword = '';
  String? _numberError;
  String? _passwordError;
  String? _confirmPasswordError;

  bool _validateForm() {
    setState(() {
      _numberError = RegExp(r'^\d{10}$').hasMatch(_number.trim())
          ? null
          : 'Please enter a valid 10-digit number';
      _passwordError = SignUpFormNotifier.isStrongPassword(_password)
          ? null
          : SignUpFormNotifier.weakPasswordMessage;
      _confirmPasswordError = _password == _confirmPassword
          ? null
          : 'Confirm Password and Password must match';
    });

    return _numberError == null &&
        _passwordError == null &&
        _confirmPasswordError == null;
  }

  Future<void> _resetPassword() async {
    if (!_validateForm()) return;

    final isReset = await AuthRepository().resetPassword(_number, _password);
    if (!mounted) return;

    if (!isReset) {
      setState(() => _numberError = 'No account found. Please sign up');
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password updated. Please log in')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(backgroundColor: AppColors.white, elevation: 0),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  'Reset Password',
                  fontSize: 28.sp,
                  fontWeight: Fonts.bold,
                ),
                CustomText(
                  'Enter your registered number and a new password',
                  color: AppColors.textSecondary,
                ),
                SizedBox(height: 24.h),
                AppTextField(
                  hintText: 'Enter Phone no',
                  prefixIcon: Icons.person,
                  errorText: _numberError,
                  keyboardType: TextInputType.number,
                  onChanged: (value) => _number = value,
                  maxLength: 10,
                ),
                SizedBox(height: 16.h),
                AppTextField(
                  hintText: 'Enter New Password',
                  prefixIcon: Icons.lock_rounded,
                  errorText: _passwordError,
                  onChanged: (value) => _password = value,
                  obscureText: true,
                ),
                SizedBox(height: 16.h),
                AppTextField(
                  hintText: 'Enter Confirm Password',
                  prefixIcon: Icons.lock_rounded,
                  errorText: _confirmPasswordError,
                  onChanged: (value) => _confirmPassword = value,
                  obscureText: true,
                ),
                SizedBox(height: 24.h),
                AppButton(label: 'Reset Password', onPressed: _resetPassword),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
