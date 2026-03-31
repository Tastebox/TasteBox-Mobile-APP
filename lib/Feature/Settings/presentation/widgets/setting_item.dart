import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';

class SettingItem extends StatelessWidget {
  final IconData? icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  const SettingItem({
    super.key,
    this.icon,
    required this.title,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 0),
      leading: icon != null
          ? Icon(
              icon,
              color: AppColors.darkGreyText,
              size: 24.sp,
            )
          : null,
      title: Text(
        title,
        style: AppTextStyles.bodyStyle.copyWith(
          fontWeight: FontWeight.w500,
          fontSize: 16.sp,
        ),
      ),
      trailing: trailing ??
          Icon(
            Icons.arrow_forward_ios,
            color: AppColors.primaryRed,
            size: 16.sp,
          ),
    );
  }
}
