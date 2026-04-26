import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CustomAppBar(
        title: 'سياسة الخصوصية',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              'جمع المعلومات',
              'نقوم بجمع المعلومات اللازمة لتقديم أفضل خدمة ممكنة، بما في ذلك اسمك، عنوانك، ورقم هاتفك، وذلك لتسهيل عملية توصيل الطلبات.',
            ),
            _buildSection(
              'استخدام المعلومات',
              'تُستخدم معلوماتك الشخصية لمعالجة طلباتك، وإرسال تحديثات الحالة، وتحسين تجربتك في استخدام التطبيق.',
            ),
            _buildSection(
              'حماية البيانات',
              'نحن نطبق أعلى معايير الأمان لحماية بياناتك الشخصية من الوصول غير المصرح به أو التعديل أو الإفصاح.',
            ),
            _buildSection(
              'مشاركة المعلومات',
              'نحن لا نقوم ببيع أو تأجير معلوماتك الشخصية لأطراف ثالثة. يتم مشاركة البيانات فقط مع شركاء التوصيل لإتمام طلباتك.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: EdgeInsets.only(bottom: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.subtitleStyle.copyWith(
              color: AppColors.primaryRed,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            content,
            style: AppTextStyles.bodyStyle.copyWith(
              height: 1.6,
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }
}
