import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/Colors.dart';
import '../../../../core/utils/Images.dart';
import '../../../../core/route/screenNames.dart';
import '../../../../core/widgets/CustomButton.dart';
import '../../../../core/widgets/CustomTextField.dart';
import '../../data/signup_repository.dart';
import '../providers/auth_session_provider.dart';
import '../providers/signup_provider.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  @override
  Widget build(BuildContext context) {
    final form = ref.watch(signUpFormProvider);
    final formNotifier = ref.read(signUpFormProvider.notifier);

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
                  Image.asset(Images.logo, height: 70.h, width: 90.w),

                  Text('Welcome,', style: TextStyle(fontSize: 28.sp)),
                  Text(
                    'Enter your details to register',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  SizedBox(height: 24.h),

                  AppTextField(
                    hintText: 'Enter your Name',
                    prefixIcon: Icons.person,
                    errorText: form.nameError,
                    onChanged: formNotifier.updateName,
                  ),
                  SizedBox(height: 16.h),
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
                    hintText: 'Enter Your Password',
                    errorText: form.passwordError,
                    prefixIcon: Icons.lock_rounded,
                    suffixIcon: Icons.remove_red_eye_rounded,
                    onChanged: formNotifier.updatePassword,
                    obscureText: true,
                  ),
                  SizedBox(height: 16.h),
                  AppTextField(
                    hintText: 'Enter Confirm Password',
                    errorText: form.confirmPasswordError,
                    prefixIcon: Icons.lock_rounded,
                    suffixIcon: Icons.remove_red_eye_rounded,
                    onChanged: formNotifier.updateConfirmPassword,
                    obscureText: true,
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () => context.push(ScreenNames.FORGOT_PASSWORD),
                        child: Text(
                          "Forgot Password?",
                          textAlign: TextAlign.right,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),

                  AppButton(
                    label: 'Sign up',
                    onPressed: () async {
                      final isValid = formNotifier.validateForm();
                      if (!isValid) return;

                      final session = ref.read(authSessionProvider);
                      final result = await SignUpRepository().signUp(
                        phone: form.number,
                        name: form.name,
                        password: form.password,
                      );
                      if (!context.mounted) return;

                      switch (result) {
                        case SignUpResult.success:
                          await session.login(phone: form.number);
                          if (context.mounted) {
                            context.go(ScreenNames.BOTTOM_TABS);
                          }
                        case SignUpResult.alreadyRegistered:
                          formNotifier.showNumberError(
                            'Number already registered. Please sign in',
                          );
                      }
                    },
                  ),
                  SizedBox(height: 24.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          "Already have an account?",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.canPop()
                            ? context.pop()
                            : context.go(ScreenNames.LOGIN),
                        child: const Text(
                          " Sign In",
                          style: TextStyle(color: Colors.blue),
                          overflow: TextOverflow.ellipsis,
                        ),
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
