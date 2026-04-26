import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';

class AboutUsView extends StatelessWidget {
  const AboutUsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CustomAppBar(
        title: 'عنا',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset(
                'assets/images/logo.png', // تأكد من مسار اللوجو عندك
                height: 120.h,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.restaurant_menu,
                  size: 80.sp,
                  color: AppColors.primaryRed,
                ),
              ),
            ),
            SizedBox(height: 30.h),
            Text(
              'من نحن',
              style: AppTextStyles.subtitleStyle.copyWith(
                color: AppColors.primaryRed,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'تطبيق Tasteify هو وجهتك الأولى للحصول على أفضل الوجبات والمواد الغذائية بجودة عالية وتوصيل سريع. نحن نهدف إلى تسهيل عملية التسوق وتوفير تجربة مستخدم فريدة تلبي جميع احتياجاتكم اليومية.',
              style: AppTextStyles.bodyStyle.copyWith(
                height: 1.6,
                fontSize: 15.sp,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'رؤيتنا',
              style: AppTextStyles.subtitleStyle.copyWith(
                color: AppColors.primaryRed,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'أن نكون الخيار المفضل لكل بيت، من خلال تقديم خدماتنا بأعلى معايير الدقة والاحترافية والاهتمام بأدق التفاصيل لضمان رضاكم الدائم.',
              style: AppTextStyles.bodyStyle.copyWith(
                height: 1.6,
                fontSize: 15.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
