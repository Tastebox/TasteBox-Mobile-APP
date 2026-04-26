import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Feature/Auth/ViewModel/auth_cubit.dart';
import 'package:tasteify/Feature/Auth/presentation/widgets/loginButton.dart';
import 'package:tasteify/Feature/Auth/presentation/widgets/loginTextField.dart';
import 'package:tasteify/Feature/Auth/presentation/widgets/registerNow.dart';
import 'package:tasteify/Feature/Auth/presentation/widgets/rememberandforget.dart';
import 'package:tasteify/root.dart';
import 'SocialLogin.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  void _showAuthSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        content: Text(
          message,
          style: AppTextStyles.bodyStyle.copyWith(
            color: AppColors.white,
            fontSize: 13.sp,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is loginSuccess) {
          _showAuthSnackBar(context, 'تم تسجيل الدخول بنجاح', AppColors.success);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const Root()),
          );
        }

        if (state is loginError) {
          _showAuthSnackBar(context, state.error, AppColors.error);
        }
      },
      builder: (context, state) {
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(40.r),
              topRight: Radius.circular(40.r),
            ),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 25.h),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LoginTextField(
                    controller: _usernameController,
                    label: 'اسم المستخدم',
                    hint: 'اكتب اسم المستخدم هنا',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: 18.h),
                  LoginTextField(
                    controller: _passwordController,
                    label: 'كلمة المرور',
                    hint: 'اكتب كلمة المرور هنا',
                    obscure: true,
                    keyboardType: TextInputType.visiblePassword,
                  ),
                  const RememberAndForgotRow(),
                  SizedBox(height: 15.h),
                  state is loginLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                          color: AppColors.primaryRed,
                        ))
                      : LoginButton(
                          text: 'تسجيل الدخول',
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              context.read<AuthCubit>().login(
                                    _usernameController.text,
                                    _passwordController.text,
                                  );
                            }
                          },
                        ),
                  SizedBox(height: 18.h),
                  const OrDivider(),
                  SizedBox(height: 18.h),
                  SocialLoginButton(
                    icon: Icons.g_mobiledata,
                    text: 'تابع باستخدام جوجل',
                    iconColor: Colors.red,
                    onPressed: () {
                      context.read<AuthCubit>().googleSignInMethod();
                    },
                  ),
                  SizedBox(height: 20.h),
                  const RegisterNowText(),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'او',
        style: AppTextStyles.bodyStyle.copyWith(
          fontSize: 13.sp,
          color: AppColors.greyText,
          fontWeight: FontWeight.normal,
        ),
      ),
    );
  }
}
