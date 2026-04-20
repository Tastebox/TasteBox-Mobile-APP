import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart'; // غير المسار حسب مشروعك

class OrderDetailsView extends StatelessWidget {
  const OrderDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CustomAppBar(
        title: 'التوصيل',
        showBackButton: true, // أو false حسب رغبتك
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // عنوان: اختر الطريقة
            Text(
              'اختر الطريقه:',
              style: AppTextStyles.subtitleStyle.copyWith(fontSize: 18.sp),
            ),
            SizedBox(height: 12.h),

            // خيارات التوصيل
            Row(
              children: [
                // استلام فرع
                Expanded(
                  child: _buildDeliveryOption(
                    text: 'استلام فرع',
                    isSelected: false,
                  ),
                ),
                SizedBox(width: 12.w),
                // توصيل للمنزل
                Expanded(
                  child: _buildDeliveryOption(
                    text: 'توصيل للمنزل',
                    isSelected: true,
                  ),
                ),
              ],
            ),

            SizedBox(height: 24.h),

            // عنوان: اختر العنوان
            Text(
              'اختر العنوان:',
              style: AppTextStyles.subtitleStyle.copyWith(fontSize: 18.sp),
            ),
            SizedBox(height: 12.h),

            // بطاقة العنوان
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.greyBorder),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Radio button
                  Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primaryRed, width: 2),
                    ),
                    child: Center(
                      child: Container(
                        width: 12.w,
                        height: 12.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryRed,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  // العنوان
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAddressRow('المنطقه :', 'ابو شاهين'),
                        _buildAddressRow('شارع :', 'اكتوبر'),
                        _buildAddressRow('تفاصيل :', 'بجوار الاسناوي'),
                        _buildAddressRow('الدور :', '1'),
                        _buildAddressRow('شقه :', '1'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 12.h),

            // زر تغيير العنوان
            Center(
              child: TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                ),
                child: Text(
                  'تغيير العنوان؟',
                  style: AppTextStyles.bodyStyle.copyWith(
                    color: Colors.white,
                    fontSize: 16.sp,
                  ),
                ),
              ),
            ),

            SizedBox(height: 32.h),

            // رسوم التوصيل والإجمالي
            _buildPriceRow('رسوم التوصيل', '30.0 جم'),
            SizedBox(height: 8.h),
            _buildPriceRow('الإجمالي', '38.10 جم', isTotal: true),

            SizedBox(height: 40.h),

            // زر الاستمرار
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                ),
                child: Text(
                  'الاستمرار إلى الدفع',
                  style: AppTextStyles.bodyStyle.copyWith(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget لخيار التوصيل
  Widget _buildDeliveryOption({required String text, required bool isSelected}) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? AppColors.primaryRed : AppColors.greyBorder,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12.r),
        color: isSelected ? AppColors.lightRedBackground : Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            text,
            style: AppTextStyles.bodyStyle.copyWith(
              color: isSelected ? AppColors.primaryRed : AppColors.blackText,
              fontSize: 15.sp,
            ),
          ),
          SizedBox(width: 8.w),
          Icon(
            isSelected ? Icons.check_circle : Icons.circle_outlined,
            color: isSelected ? AppColors.primaryRed : AppColors.greyText,
            size: 22.sp,
          ),
        ],
      ),
    );
  }

  // Widget لسطر العنوان
  Widget _buildAddressRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyStyle.copyWith(
              color: AppColors.greyText,
              fontSize: 14.sp,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodyStyle.copyWith(
                fontSize: 14.sp,
                color: AppColors.blackText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget للسعر
  Widget _buildPriceRow(String label, String amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: isTotal ? 17.sp : 15.sp,
            color: isTotal ? AppColors.blackText : AppColors.greyText,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        Text(
          amount,
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: isTotal ? 17.sp : 15.sp,
            color: isTotal ? AppColors.primaryRed : AppColors.blackText,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}