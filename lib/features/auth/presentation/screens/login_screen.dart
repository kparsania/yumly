import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:yumly/core/utils/Images.dart';
import 'package:yumly/core/widgets/CustomImage.dart';
import 'package:yumly/core/widgets/CustomText.dart';
import '../../../../core/route/screenNames.dart';
import '../../../../core/utils/Colors.dart';
import '../../../../core/widgets/CustomButton.dart';
import '../../../../core/widgets/CustomTextField.dart';
import '../../data/login_repository.dart';
import '../providers/auth_session_provider.dart';
import '../providers/login_provider.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(loginFormProvider);
    final formNotifier = ref.read(loginFormProvider.notifier);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110.w,
                    child: CustomImage(
                      source: Images.logo,
                      height: 70.h,
                      width: 90.w,
                    ),
                  ),

                  CustomText('Welcome Back,', fontSize: 28.sp),
                  CustomText(
                    'Enter your details and products',
                    color: AppColors.textSecondary,
                  ),

                  SizedBox(height: 24.h),

                  AppTextField(
                    hintText: 'Enter Phone no',
                    prefixIcon: Icons.person,
                    errorText: form.numberError,
                    keyboardType: TextInputType.number,
                    onChanged: formNotifier.updateNumber,
                    maxLength: 10,
                  ),

                  SizedBox(height: 16.h),

                  AppTextField(
                    hintText: 'Enter Password',
                    errorText: form.passwordError,
                    prefixIcon: Icons.lock_rounded,
                    suffixIcon: Icons.remove_red_eye_rounded,
                    onChanged: formNotifier.updatePassword,
                    obscureText: true,
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () => context.push(ScreenNames.FORGOT_PASSWORD),
                        child: CustomText(
                          "Forgot Password?",
                          textAlign: TextAlign.right,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),

                  AppButton(
                    label: 'Login',
                    onPressed: () async {
                      final isValid = formNotifier.validateForm();
                      if (!isValid) return;

                      final session = ref.read(authSessionProvider);
                      final result = await AuthRepository().login(
                        form.number,
                        form.password,
                      );
                      if (!context.mounted) return;

                      switch (result) {
                        case LoginResult.success:
                          await session.login(phone: form.number);
                          if (context.mounted) {
                            context.go(ScreenNames.BOTTOM_TABS);
                          }
                        case LoginResult.notRegistered:
                          formNotifier.showErrors(
                            numberError: 'No account found. Please sign up',
                          );
                        case LoginResult.wrongPassword:
                          formNotifier.showErrors(
                            passwordError: 'Incorrect password',
                          );
                      }
                    },
                  ),
                  SizedBox(height: 24.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: CustomText(
                          "Don't have an account?",
                          overflow: TextOverflow.ellipsis,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.push(ScreenNames.SIGN_UP),
                        child: const CustomText(" Sign up", color: Colors.blue),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
