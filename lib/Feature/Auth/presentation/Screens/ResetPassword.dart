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

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _resetToken;

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    if (value.length < 8) {
      return 'كلمة المرور يجب أن لا تقل عن 8 أحرف';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'يجب أن تحتوي على حرف كبير واحد على الأقل (A-Z)';
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'يجب أن تحتوي على حرف صغير واحد على الأقل (a-z)';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'يجب أن تحتوي على رقم واحد على الأقل';
    }
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'يجب أن تحتوي على رمز خاص واحد على الأقل (!@#%^&*)';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryRed,
      body: Column(
        children: [
          const Header(
            title: 'تعيين كلمة المرور',
            subtitle:
                'أدخل الكود المرسل إليك وكلمة المرور الجديدة لاستعادة الوصول لحسابك.',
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
              child: BlocConsumer<AuthCubit, AuthState>(
                listener: (context, state) {
                  if (state is ForgotPasswordVerifyOtpSuccess) {
                    setState(() {
                      _resetToken = state.resetToken;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.success,
                        content: Text('تم التحقق من الكود بنجاح!',
                            style: AppTextStyles.bodyStyle
                                .copyWith(color: Colors.white)),
                      ),
                    );
                  } else if (state is ForgotPasswordVerifyOtpError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.primaryRed,
                        content: Text(state.error,
                            style: AppTextStyles.bodyStyle
                                .copyWith(color: Colors.white)),
                      ),
                    );
                  } else if (state is ResetPasswordSuccess) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.success,
                        content: Text('تم تغيير كلمة المرور بنجاح!',
                            style: AppTextStyles.bodyStyle
                                .copyWith(color: Colors.white)),
                      ),
                    );
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  } else if (state is ResetPasswordError) {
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
                  return SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          if (_resetToken == null) ...[
                            LoginTextField(
                              label: 'كود التحقق (OTP)',
                              hint: '123456',
                              controller: _otpController,
                              keyboardType: TextInputType.number,
                              validator: (v) =>
                                  v!.isEmpty ? 'يرجى إدخال كود التحقق' : null,
                            ),
                            SizedBox(height: 30.h),
                            state is ForgotPasswordVerifyOtpLoading
                                ? const CircularProgressIndicator(
                                    color: AppColors.primaryRed)
                                : LoginButton(
                                    text: 'تحقق من الكود',
                                    onPressed: () {
                                      if (_formKey.currentState!.validate()) {
                                        context
                                            .read<AuthCubit>()
                                            .forgotPasswordVerifyOtp(
                                              email: widget.email,
                                              code: _otpController.text,
                                            );
                                      }
                                    },
                                  ),
                          ] else ...[
                            LoginTextField(
                              label: 'كلمة المرور الجديدة',
                              hint: '********',
                              controller: _passwordController,
                              obscure: true,
                              validator: _passwordValidator,
                            ),
                            SizedBox(height: 15.h),
                            LoginTextField(
                              label: 'تأكيد كلمة المرور',
                              hint: '********',
                              controller: _confirmPasswordController,
                              obscure: true,
                              validator: (v) {
                                if (v!.isEmpty) return 'يرجى تأكيد كلمة المرور';
                                if (v != _passwordController.text) {
                                  return 'كلمتا المرور غير متطابقتين';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 30.h),
                            state is ResetPasswordLoading
                                ? const CircularProgressIndicator(
                                    color: AppColors.primaryRed)
                                : LoginButton(
                                    text: 'حفظ كلمة المرور',
                                    onPressed: () {
                                      if (_formKey.currentState!.validate()) {
                                        context.read<AuthCubit>().resetPassword(
                                              email: widget.email,
                                              resetToken: _resetToken!,
                                              newPassword:
                                                  _passwordController.text,
                                            );
                                      }
                                    },
                                  ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
