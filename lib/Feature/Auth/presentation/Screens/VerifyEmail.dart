import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Feature/Auth/ViewModel/auth_cubit.dart';
import 'package:tasteify/Feature/Auth/presentation/Screens/Login.dart';
import 'package:tasteify/Feature/Auth/presentation/widgets/Header.dart';
import 'package:tasteify/Feature/Auth/presentation/widgets/loginButton.dart';
import 'package:tasteify/Feature/Auth/presentation/widgets/loginTextField.dart';

class VerifyEmailScreen extends StatefulWidget {
  final String email;
  const VerifyEmailScreen({super.key, required this.email});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _codeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryRed,
      body: Column(
        children: [
          Header(
            title: 'تأكيد الحساب',
            subtitle: 'تم إرسال كود التحقق إلى ${widget.email}. يرجى إدخال الكود لتفعيل حسابك.',
          ),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40.r),
                  topRight: Radius.circular(40.r),
                ),
              ),
              child: Column(
                children: [
                  SizedBox(height: 30.h),
                  LoginTextField(
                    label: 'كود التحقق',
                    hint: '123456',
                    controller: _codeController,
                  ),
                  SizedBox(height: 30.h),
                  BlocConsumer<AuthCubit, AuthState>(
                    listener: (context, state) {
                      if (state is VerifyEmailSuccess) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.success,
                            content: Text('تم تفعيل الحساب بنجاح!', style: AppTextStyles.bodyStyle.copyWith(color: Colors.white)),
                          ),
                        );
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                          (route) => false,
                        );
                      } else if (state is VerifyEmailError) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.primaryRed,
                            content: Text(state.error, style: AppTextStyles.bodyStyle.copyWith(color: Colors.white)),
                          ),
                        );
                      }
                    },
                    builder: (context, state) {
                      return state is VerifyEmailLoading
                          ? const CircularProgressIndicator(color: AppColors.primaryRed)
                          : LoginButton(
                              text: 'تأكيد',
                              onPressed: () {
                                if (_codeController.text.isNotEmpty) {
                                  context.read<AuthCubit>().verifyEmail(
                                        email: widget.email,
                                        code: _codeController.text,
                                      );
                                }
                              },
                            );
                    },
                  ),
                  SizedBox(height: 20.h),
                  TextButton(
                    onPressed: () {
                      context.read<AuthCubit>().resendOtp(email: widget.email);
                    },
                    child: Text(
                      'إعادة إرسال الكود',
                      style: AppTextStyles.bodyStyle.copyWith(color: AppColors.primaryRed, fontSize: 13.sp),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
