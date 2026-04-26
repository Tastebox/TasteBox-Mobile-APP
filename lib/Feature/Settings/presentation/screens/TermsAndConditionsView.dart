import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';

class TermsAndConditionsView extends StatelessWidget {
  const TermsAndConditionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CustomAppBar(
        title: 'الشروط والأحكام',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              'قبول الشروط',
              'باستخدامك لتطبيق Tasteify، فإنك توافق على الالتزام بجميع الشروط والأحكام المذكورة هنا. يرجى قراءتها بعناية قبل البدء في استخدام الخدمات.',
            ),
            _buildSection(
              'حساب المستخدم',
              'أنت مسؤول عن الحفاظ على سرية معلومات حسابك وكلمة المرور، وعن جميع الأنشطة التي تحدث تحت حسابك.',
            ),
            _buildSection(
              'الطلبات والأسعار',
              'نحن نبذل قصارى جهدنا لضمان دقة الأسعار وتوافر المنتجات، ولكننا نحتفظ بالحق في تعديل الأسعار أو إلغاء الطلبات في حالة حدوث خطأ تقني أو نفاد المخزون.',
            ),
            _buildSection(
              'سياسة الإلغاء',
              'يمكن إلغاء الطلبات فقط في حالة كانت حالة الطلب "قيد الانتظار". بمجرد البدء في تجهيز الطلب، قد لا يتم قبول طلب الإلغاء.',
            ),
            _buildSection(
              'تعديل الشروط',
              'نحتفظ بالحق في تحديث أو تغيير الشروط والأحكام في أي وقت، وسيتم إخطار المستخدمين بأي تغييرات جوهرية عبر التطبيق.',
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
