import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Feature/Search/presentation/Screen/SearchView.dart';

class SearchField extends StatelessWidget {
  const SearchField({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SearchView()),
      ),
      child: AbsorbPointer(
        child: TextFormField(
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: 16.sp,
            color: AppColors.blackText,
          ),
          decoration: InputDecoration(
            suffixIcon: Icon(Icons.search_rounded, size: 28.sp, color: AppColors.primaryRed),
            hintText: 'ابحث عن منتجك المفضل...',
            filled: true,
            fillColor: AppColors.lightGrey,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide.none,
            ),
            hintStyle: AppTextStyles.hintStyle.copyWith(fontSize: 14.sp),
            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          ),
          textAlign: TextAlign.right,
        ),
      ),
    );
  }
}
