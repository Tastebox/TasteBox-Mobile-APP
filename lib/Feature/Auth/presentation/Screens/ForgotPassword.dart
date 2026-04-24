import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Feature/Auth/ViewModel/auth_cubit.dart';
import 'package:tasteify/Feature/Auth/presentation/Screens/ResetPassword.dart';
import 'package:tasteify/Feature/Auth/presentation/widgets/Header.dart';
import 'package:tasteify/Feature/Auth/presentation/widgets/loginButton.dart';
import 'package:tasteify/Feature/Auth/presentation/widgets/loginTextField.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryRed,
      body: Column(
        children: [
          const Header(
            title: 'نسيت كلمة المرور؟',
            subtitle:
                'أدخل بريدك الإلكتروني وسنرسل لك كوداً لاستعادة كلمة المرور الخاصة بك.',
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
                    label: 'البريد الإلكتروني',
                    hint: 'example@mail.com',
                    controller: _emailController,
                  ),
                  SizedBox(height: 30.h),
                  BlocConsumer<AuthCubit, AuthState>(
                    listener: (context, state) {
                      if (state is ForgotPasswordSendOtpSuccess) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ResetPasswordScreen(email: state.email),
                          ),
                        );
                      } else if (state is ForgotPasswordSendOtpError) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.primaryRed,
                            content: Text(state.error,
                                style: AppTextStyles.bodyStyle
                                    .copyWith(color: Colors.white)),
                          ),
                        );
                      }
                    },
                    builder: (context, state) {
                      return state is ForgotPasswordSendOtpLoading
                          ? const CircularProgressIndicator(
                              color: AppColors.primaryRed)
                          : LoginButton(
                              text: 'إرسال الكود',
                              onPressed: () {
                                if (_emailController.text.isNotEmpty) {
                                  context
                                      .read<AuthCubit>()
                                      .forgotPasswordSendOtp(
                                        email: _emailController.text,
                                      );
                                }
                              },
                            );
                    },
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
