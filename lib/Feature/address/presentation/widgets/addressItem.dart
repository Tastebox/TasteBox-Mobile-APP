import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';

class AddressItem extends StatelessWidget {
  final String street;
  final String city;
  final String state;
  final String buildingNumber;
  final String floor;
  final String apartment;
  final String landmark;
  final String phoneNumber;
  final bool isDefault;

  final VoidCallback? onSetDefault;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const AddressItem({
    super.key,
    required this.street,
    required this.city,
    required this.state,
    required this.buildingNumber,
    required this.floor,
    required this.apartment,
    required this.landmark,
    required this.phoneNumber,
    required this.isDefault,
    this.onSetDefault,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDefault
              ? AppColors.primaryRed
              : Colors.black.withOpacity(0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  "$street - $city",
                  style: AppTextStyles.bodyStyle.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (isDefault)
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.primaryRed,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    'افتراضي',
                    style: AppTextStyles.bodyStyle.copyWith(
                      color: Colors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            "عمارة $buildingNumber، دور $floor، شقة $apartment",
            style: AppTextStyles.bodyStyle.copyWith(
              fontSize: 13.sp,
              color: AppColors.greyText,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            state,
            style: AppTextStyles.bodyStyle.copyWith(
              fontSize: 13.sp,
              color: AppColors.greyText,
            ),
          ),
          if (landmark.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              "علامة مميزة: $landmark",
              style: AppTextStyles.bodyStyle.copyWith(
                fontSize: 13.sp,
                color: AppColors.greyText,
              ),
            ),
          ],
          SizedBox(height: 8.h),
          Row(
            children: [
              Icon(Icons.phone, size: 16.sp, color: AppColors.greyText),
              SizedBox(width: 6.w),
              Text(
                phoneNumber,
                style: AppTextStyles.bodyStyle.copyWith(
                  fontSize: 13.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Radio<bool>(
                value: true,
                groupValue: isDefault,
                activeColor: AppColors.primaryRed,
                onChanged: (_) {
                  if (onSetDefault != null) onSetDefault!();
                },
              ),
              Text(
                'تعيين كعنوان افتراضي',
                style: AppTextStyles.bodyStyle.copyWith(fontSize: 13.sp),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (onEdit != null)
                TextButton(
                  onPressed: onEdit,
                  child: Text(
                    'تعديل',
                    style: AppTextStyles.bodyStyle.copyWith(
                      color: AppColors.primaryRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              if (onDelete != null)
                TextButton(
                  onPressed: onDelete,
                  child: Text(
                    'حذف',
                    style: AppTextStyles.bodyStyle.copyWith(
                      color: AppColors.primaryRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
