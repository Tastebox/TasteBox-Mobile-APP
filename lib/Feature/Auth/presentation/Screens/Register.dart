import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Feature/Auth/ViewModel/auth_cubit.dart';
import 'package:tasteify/Feature/Auth/presentation/Screens/VerifyEmail.dart';
import 'package:tasteify/Feature/Auth/presentation/widgets/Header.dart';
import 'package:tasteify/Feature/Auth/presentation/widgets/loginButton.dart';
import 'package:tasteify/Feature/Auth/presentation/widgets/loginTextField.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fNameController = TextEditingController();
  final _lNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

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
    return Scaffold(
      backgroundColor: AppColors.primaryRed,
      body: Column(
        children: [
          const Header(
            title: 'إنشاء حساب جديد',
            subtitle:
                'سجل الآن لتستمتع بأفضل تجربة طلب طعام وتصلك أحدث العروض والخصومات.',
          ),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40.r),
                  topRight: Radius.circular(40.r),
                ),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: LoginTextField(
                              label: 'الاسم الأول',
                              hint: 'ادخل الاسم الأول',
                              controller: _fNameController,
                              validator: (v) =>
                                  v!.isEmpty ? 'يرجى إدخال الاسم الأول' : null,
                            ),
                          ),
                          SizedBox(width: 15.w),
                          Expanded(
                            child: LoginTextField(
                              label: 'الاسم الأخير',
                              hint: 'ادخل الاسم الأخير',
                              controller: _lNameController,
                              validator: (v) =>
                                  v!.isEmpty ? 'يرجى إدخال الاسم الأخير' : null,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15.h),
                      LoginTextField(
                        label: 'رقم الهاتف',
                        hint: 'ادخل رقم هاتفك',
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (v) =>
                            v!.isEmpty ? 'يرجى إدخال رقم الهاتف' : null,
                      ),
                      SizedBox(height: 15.h),
                      LoginTextField(
                        label: 'البريد الإلكتروني',
                        hint: 'example@mail.com',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          if (v!.isEmpty) return 'يرجى إدخال البريد الإلكتروني';
                          if (!v.contains('@')) return 'بريد إلكتروني غير صالح';
                          return null;
                        },
                      ),
                      SizedBox(height: 15.h),
                      LoginTextField(
                        label: 'كلمة المرور',
                        hint: '********',
                        controller: _passwordController,
                        obscure: true,
                        keyboardType: TextInputType.visiblePassword,
                        validator: _passwordValidator,
                      ),
                      SizedBox(height: 30.h),
                      BlocConsumer<AuthCubit, AuthState>(
                        listener: (context, state) {
                          if (state is RegisterSuccess) {
                            _showAuthSnackBar(context, 'تم إنشاء الحساب بنجاح، يرجى تفعيل البريد الإلكتروني', AppColors.success);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    VerifyEmailScreen(email: state.email),
                              ),
                            );
                          } else if (state is RegisterError) {
                            _showAuthSnackBar(context, state.error, AppColors.error);
                          }
                        },
                        builder: (context, state) {
                          return state is RegisterLoading
                              ? const CircularProgressIndicator(
                                  color: AppColors.primaryRed)
                              : LoginButton(
                                  text: 'إنشاء حساب',
                                  onPressed: () {
                                    if (_formKey.currentState!.validate()) {
                                      context.read<AuthCubit>().register(
                                            firstName: _fNameController.text,
                                            lastName: _lNameController.text,
                                            phoneNumber: _phoneController.text,
                                            email: _emailController.text,
                                            password: _passwordController.text,
                                          );
                                    }
                                  },
                                );
                        },
                      ),
                      SizedBox(height: 20.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('لديك حساب بالفعل؟ ',
                              style: AppTextStyles.bodyStyle.copyWith(fontWeight: FontWeight.normal)),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Text(
                              'تسجيل الدخول',
                              style: AppTextStyles.bodyStyle.copyWith(
                                color: AppColors.primaryRed,
                              ),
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
        ],
      ),
    );
  }
}
