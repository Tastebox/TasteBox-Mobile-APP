import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Feature/Search/ViewModel/Cubit/search_cubit.dart';

class SearchBarField extends StatelessWidget {
  final TextEditingController controller;
  final SearchCubit cubit;

  const SearchBarField({
    super.key,
    required this.controller,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      style: AppTextStyles.bodyStyle.copyWith(
        fontSize: 16.sp,
        color: AppColors.blackText,
      ),
      decoration: InputDecoration(
        suffixIcon: GestureDetector(
          onTap: () => cubit.search(controller.text),
          child: Icon(Icons.search_rounded, size: 28.sp, color: AppColors.primaryRed),
        ),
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
      textInputAction: TextInputAction.search,
      onChanged: (value) => cubit.searchAsYouType(value),
      onFieldSubmitted: cubit.search,
    );
  }
}
