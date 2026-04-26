import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';

class CartLoadingWidget extends StatelessWidget {
  const CartLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primaryRed),
    );
  }
}

class CartErrorWidget extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const CartErrorWidget({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            CupertinoIcons.exclamationmark_circle,
            size: 48.sp,
            color: AppColors.error,
          ),
          SizedBox(height: 12.h),
          Text(
            errorMessage,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyStyle,
          ),
          SizedBox(height: 12.h),
          TextButton(
            onPressed: onRetry,
            child: Text(
              "حاول تاني",
              style: AppTextStyles.bodyStyle.copyWith(color: AppColors.primaryRed),
            ),
          ),
        ],
      ),
    );
  }
}

class CartEmptyWidget extends StatelessWidget {
  const CartEmptyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            CupertinoIcons.cart,
            size: 64.sp,
            color: AppColors.lightGreyText,
          ),
          SizedBox(height: 16.h),
          Text(
            "السلة فارغة حالياً",
            style: AppTextStyles.bodyStyle.copyWith(
              color: AppColors.greyText,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
