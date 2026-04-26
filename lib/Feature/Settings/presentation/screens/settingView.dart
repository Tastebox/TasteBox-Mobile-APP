import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/cache/cache_helper.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';
import 'package:tasteify/Core/widgets/custom_dialog.dart';
import 'package:tasteify/Feature/Auth/presentation/Screens/Login.dart';
import 'package:tasteify/Feature/Order/presentation/views/orderView.dart';
import 'package:tasteify/Feature/Profile/Presentation/Screens/ProfileView.dart';
import 'package:tasteify/Feature/Settings/presentation/Widgets/setting_item.dart';
import 'package:tasteify/Feature/Settings/presentation/screens/AboutUsView.dart';
import 'package:tasteify/Feature/Settings/presentation/screens/PrivacyPolicyView.dart';
import 'package:tasteify/Feature/Settings/presentation/screens/TermsAndConditionsView.dart';

class SettingView extends StatefulWidget {
  const SettingView({super.key});

  @override
  State<SettingView> createState() => _SettingViewState();
}

class _SettingViewState extends State<SettingView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const CustomAppBar(
        title: 'الاعدادات',
        showBackButton: false,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        child: Column(
          children: [
            _buildSection(
              title: 'اعدادات الحساب',
              items: [
                SettingItem(
                  icon: Icons.person_outline,
                  title: 'الملف الشخصي',
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const ProfileView()));
                  },
                ),
                SettingItem(
                  icon: Icons.payment_outlined,
                  title: 'المدفوعات',
                  onTap: () {},
                ),
                SettingItem(
                  icon: Icons.inventory_2_outlined,
                  title: 'طلباتي',
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const OrderView()));
                  },
                ),
              ],
            ),
            SizedBox(height: 20.h),
            _buildSection(
              title: 'المزيد',
              items: [
                SettingItem(
                  title: 'عنا',
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AboutUsView()));
                  },
                ),
                SettingItem(
                  title: 'سياسة الخصوصية',
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const PrivacyPolicyView()));
                  },
                ),
                SettingItem(
                  title: 'الشروط والاحكام',
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const TermsAndConditionsView()));
                  },
                ),
                SettingItem(
                    icon: Icons.logout,
                    title: 'تسجيل الخروج',
                    onTap: () {
                      showCustomDialog(
                        context: context,
                        title: 'تسجيل الخروج',
                        content: 'هل أنت متأكد من رغبتك في تسجيل الخروج؟',
                        confirmText: 'تسجيل خروج',
                        onConfirm: () async {
                          await CacheHelper().clearAllUserData();
                          if (context.mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => LoginScreen()),
                              (route) => false,
                            );
                          }
                        },
                      );
                    }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> items}) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(20.r),
      elevation: 4,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Colors.black.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(
                  left: 16.w, right: 16.w, top: 16.h, bottom: 8.h),
              child: Text(
                title,
                style: AppTextStyles.bodyStyle.copyWith(
                  color: AppColors.primaryRed,
                  fontSize: 18.sp,
                ),
              ),
            ),
            ...items,
            SizedBox(height: 10.h),
          ],
        ),
      ),
    );
  }
}
