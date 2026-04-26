import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Feature/Cart/Presentation/widgets/QuantityControls.dart';
import 'package:tasteify/Feature/Cart/ViewModel/Model/cartModel.dart';

class CartItemCard extends StatelessWidget {
  final CartItem item;

  const CartItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(10.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProductImage(imageUrl: item.productImage),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        style: AppTextStyles.bodyStyle.copyWith(
                          fontSize: 14.sp,
                          color: AppColors.blackText,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Icon(
                            CupertinoIcons.tag_fill,
                            size: 12.sp,
                            color: AppColors.primaryRed,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '${item.finalPrice.toStringAsFixed(2)} ج.م / ${item.unitSymbol}',
                            style: AppTextStyles.bodyStyle.copyWith(
                              fontSize: 12.sp,
                              color: AppColors.primaryRed,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.greyBorder),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الإجمالي',
                      style: AppTextStyles.bodyStyle.copyWith(
                        fontSize: 11.sp,
                        color: AppColors.greyText,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                    Text(
                      '${item.subtotal.toStringAsFixed(2)} ج.م',
                      style: AppTextStyles.bodyStyle.copyWith(
                        fontSize: 15.sp,
                        color: AppColors.blackText,
                      ),
                    ),
                  ],
                ),

                QuantityControls(item: item),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String imageUrl;

  const _ProductImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 75.w,
      height: 75.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        color: AppColors.lightGrey,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Icon(
            CupertinoIcons.photo,
            size: 30.sp,
            color: AppColors.lightGreyText,
          ),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(child: CupertinoActivityIndicator());
          },
        ),
      ),
    );
  }
}
