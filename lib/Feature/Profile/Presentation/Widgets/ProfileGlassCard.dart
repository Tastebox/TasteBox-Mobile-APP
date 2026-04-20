import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';

class ProfileGlassCard extends StatelessWidget {
  final List<Widget> children;

  const ProfileGlassCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(children: children),
    );
  }
}

class ProfileInfoItemWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const ProfileInfoItemWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          _buildIconContainer(),
          SizedBox(width: 12.w),
          _buildTextColumn(),
        ],
      ),
    );
  }

  Widget _buildIconContainer() {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.softRed.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Icon(icon, color: AppColors.primaryRed, size: 20.sp),
    );
  }

  Widget _buildTextColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: 12.sp,
            color: Colors.grey,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.bodyStyle.copyWith(fontSize: 14.sp),
        ),
      ],
    );
  }
}

class AddressCard extends StatelessWidget {
  final String address;
  final VoidCallback onTap;

  const AddressCard({
    super.key,
    required this.address,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Row(
          children: [
            _buildIcon(),
            SizedBox(width: 12.w),
            Expanded(child: _buildAddressText()),
            _buildArrowIcon(),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.softRed.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Icon(Icons.location_on, color: AppColors.primaryRed),
    );
  }

  Widget _buildAddressText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'العنوان الافتراضي',
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: 12.sp,
            color: Colors.grey,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          address,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyStyle.copyWith(fontSize: 14.sp),
        ),
      ],
    );
  }

  Widget _buildArrowIcon() {
    return Icon(Icons.arrow_forward_ios, size: 16.sp, color: Colors.grey);
  }
}

class ProfileDivider extends StatelessWidget {
  const ProfileDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 60.w,
      endIndent: 16.w,
      color: Colors.grey.withOpacity(0.15),
    );
  }
}

class EditButton extends StatelessWidget {
  final VoidCallback onPressed;

  const EditButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryRed,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          'تعديل البيانات',
          style: AppTextStyles.bodyStyle.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}