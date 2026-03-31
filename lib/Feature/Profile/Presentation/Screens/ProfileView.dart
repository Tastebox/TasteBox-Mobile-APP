import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'الملف الشخصي',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
        child: Column(
          children: [
            Center(
              child: Stack(
                children: [
                  Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primaryRed, width: 2.w),
                    ),
                    child: CircleAvatar(
                      radius: 60.r,
                      backgroundColor: AppColors.softRed,
                      child: Icon(
                        Icons.person,
                        size: 70.sp,
                        color: AppColors.primaryRed,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: const BoxDecoration(
                        color: AppColors.primaryRed,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 18.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'أحمد محمد علي',
              style: AppTextStyles.titleStyle.copyWith(fontSize: 22.sp),
            ),
            Text(
              'ahmed.mohamed@example.com',
              style: AppTextStyles.bodyStyle.copyWith(
                color: AppColors.greyText,
                fontWeight: FontWeight.normal,
              ),
            ),
            SizedBox(height: 32.h),

            // Info Fields Section
            _buildInfoContainer([
              _buildInfoItem(
                icon: Icons.person_outline,
                label: 'الاسم الكامل',
                value: 'أحمد محمد علي',
              ),
              _buildDivider(),
              _buildInfoItem(
                icon: Icons.email_outlined,
                label: 'البريد الإلكتروني',
                value: 'ahmed.mohamed@example.com',
              ),
              _buildDivider(),
              _buildInfoItem(
                icon: Icons.phone_android_outlined,
                label: 'رقم الهاتف',
                value: '01234567890',
              ),
              _buildDivider(),
              _buildInfoItem(
                icon: Icons.location_on_outlined,
                label: 'العنوان',
                value: 'القاهرة، مصر',
              ),
            ]),

            SizedBox(height: 40.h),

            // Edit Button
            SizedBox(
              width: double.infinity,
              height: 55.h,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'تعديل البيانات',
                  style: AppTextStyles.bodyStyle.copyWith(
                    color: Colors.white,
                    fontSize: 18.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoContainer(List<Widget> children) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20.r),
      elevation: 4,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
        ),
        child: Column(
          children: children,
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: AppColors.softRed.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryRed,
              size: 22.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.bodyStyle.copyWith(
                  color: AppColors.greyText,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.normal,
                ),
              ),
              Text(
                value,
                style: AppTextStyles.bodyStyle.copyWith(
                  fontSize: 15.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 60.w,
      endIndent: 16.w,
      color: Colors.black.withOpacity(0.05),
    );
  }
}
