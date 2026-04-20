import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/cache/cache_helper.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';
import 'package:tasteify/Feature/Auth/presentation/Screens/Login.dart';
import 'package:tasteify/Feature/Profile/Presentation/Screens/ProfileView.dart';
import 'package:tasteify/Feature/Settings/presentation/Widgets/setting_item.dart';

class SettingView extends StatefulWidget {
  const SettingView({super.key});

  @override
  State<SettingView> createState() => _SettingViewState();
}

class _SettingViewState extends State<SettingView> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                    Navigator.push(context,
                        MaterialPageRoute(builder: (context) => const ProfileView()));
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
                  onTap: () {},
                ),
                SettingItem(
                  icon: Icons.notifications_none_outlined,
                  title: 'اشعارات فورية',
                  trailing: Switch(
                    value: _notificationsEnabled,
                    activeColor: Colors.white,
                    activeTrackColor: AppColors.primaryRed,
                    onChanged: (value) {
                      setState(() {
                        _notificationsEnabled = value;
                      });
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),
            _buildSection(
              title: 'المزيد',
              items: [
                SettingItem(
                  title: 'عنا',
                  onTap: () {},
                ),
                SettingItem(
                  title: 'سياسة الخصوصية',
                  onTap: () {},
                ),
                SettingItem(
                  title: 'الشروط والاحكام',
                  onTap: () {},
                ),
                SettingItem(
                  icon: Icons.logout,
                  title: 'تسجيل الخروج',
                    onTap: () {

                      CacheHelper().removeData(key: 'token');
                      CacheHelper().removeData(key: 'refreshToken');
                      CacheHelper().removeData(key: 'refreshTokenExpiration');
                      CacheHelper().removeData(key: 'id');
                      CacheHelper().removeData(key: 'email');
                      CacheHelper().removeData(key: 'firstName');
                      CacheHelper().removeData(key: 'lastName');
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                            (route) => false,
                      );
                    }
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> items}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20.r),
      elevation: 4,
      child: Container(
        decoration: BoxDecoration(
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
