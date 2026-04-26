import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';

class SearchEmptyState extends StatelessWidget {
  final String? query;

  const SearchEmptyState({super.key, this.query});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Container(
        height: 0.6.sh, // يضمن التوسيط الرأسي حتى مع وجود الكيبورد
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(CupertinoIcons.search,
                size: 56.sp, color: AppColors.lightGreyText),
            SizedBox(height: 12.h),
            Text(
              query != null ? 'لا توجد نتائج لـ "$query"' : 'ابحث عن أي منتج تحبه...',
              style: AppTextStyles.bodyStyle.copyWith(
                color: AppColors.greyText,
                fontWeight: FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
