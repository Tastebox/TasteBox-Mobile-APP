import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';

class ProductCard extends StatefulWidget {
  final String imagePath;
  final String productName;
  final String price;
  final String? discount;
  final bool isWeighedProduct;
  final String unitSymbol;
  final VoidCallback? onAddPressed;
  final VoidCallback? onFavoritePressed;
  final bool isFavorite;
  final bool isInCart;
  final bool isOutOfStock;

  const ProductCard({
    super.key,
    required this.imagePath,
    required this.productName,
    required this.price,
    this.discount,
    this.isWeighedProduct = false,
    this.unitSymbol = '',
    this.onAddPressed,
    this.onFavoritePressed,
    this.isFavorite = false,
    this.isInCart = false,
    this.isOutOfStock = false,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard>
    with TickerProviderStateMixin {
  late AnimationController _favController;
  late Animation<double> _favScale;

  late AnimationController _cartController;
  late Animation<double> _cartScale;

  @override
  void initState() {
    super.initState();
    // Animation for Favorite
    _favController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _favScale = TweenSequence([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.4)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.4, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_favController);

    // Animation for Cart
    _cartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _cartScale = TweenSequence([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.2)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.2, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_cartController);
  }

  @override
  void dispose() {
    _favController.dispose();
    _cartController.dispose();
    super.dispose();
  }

  void _handleFav() {
    _favController.forward(from: 0);
    widget.onFavoritePressed?.call();
  }

  void _handleCart() {
    _cartController.forward(from: 0);
    widget.onAddPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.greyBorder.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              Container(
                height: 100.h,
                decoration: BoxDecoration(
                  color: AppColors.lightGrey.withOpacity(0.5),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12.r),
                    topRight: Radius.circular(12.r),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12.r),
                    topRight: Radius.circular(12.r),
                  ),
                  child: Image.network(
                    widget.imagePath,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Icon(
                          CupertinoIcons.photo,
                          size: 30.sp,
                          color: AppColors.lightGreyText,
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CupertinoActivityIndicator(radius: 10.r),
                      );
                    },
                  ),
                ),
              ),
              if (widget.discount != null && widget.discount!.isNotEmpty)
                Positioned(
                  top: 6.h,
                  left: 6.w,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: AppColors.darkerRed.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(CupertinoIcons.tag_fill,
                            size: 10.sp, color: AppColors.white),
                        SizedBox(width: 3.w),
                        Text(
                          widget.discount!,
                          style: AppTextStyles.bodyStyle.copyWith(
                            fontSize: 10.sp,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (widget.isOutOfStock)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12.r),
                      topRight: Radius.circular(12.r),
                    ),
                    child: Container(
                      color: Colors.black.withOpacity(0.45),
                      child: Center(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 5.h),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            'غير متوفر',
                            style: AppTextStyles.bodyStyle.copyWith(
                              color: AppColors.white,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 6.h,
                right: 6.w,
                child: GestureDetector(
                  onTap: _handleFav,
                  child: ScaleTransition(
                    scale: _favScale,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, anim) =>
                          ScaleTransition(scale: anim, child: child),
                      child: Icon(
                        widget.isFavorite
                            ? CupertinoIcons.heart_fill
                            : CupertinoIcons.heart,
                        key: ValueKey(widget.isFavorite),
                        size: 22.sp,
                        color: widget.isFavorite
                            ? AppColors.primaryRed
                            : AppColors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.all(8.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.productName,
                  style: AppTextStyles.bodyStyle.copyWith(
                    fontSize: 15.sp,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 6.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RichText(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: widget.price,
                                  style: AppTextStyles.bodyStyle.copyWith(
                                    fontSize: 13.sp,
                                    color: AppColors.primaryRed,
                                  ),
                                ),
                                if (widget.isWeighedProduct &&
                                    widget.unitSymbol.isNotEmpty)
                                  TextSpan(
                                    text: ' / ${widget.unitSymbol}',
                                    style: AppTextStyles.bodyStyle.copyWith(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.normal,
                                      color: AppColors.greyText,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: widget.isOutOfStock ? null : _handleCart,
                      child: ScaleTransition(
                        scale: _cartScale,
                        child: Container(
                          width: 32.w,
                          height: 32.h,
                          decoration: BoxDecoration(
                            color: widget.isOutOfStock
                                ? AppColors.lightGrey
                                : widget.isInCart
                                    ? AppColors.success
                                    : AppColors.primaryRed,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            widget.isOutOfStock
                                ? CupertinoIcons.xmark
                                : widget.isInCart
                                    ? CupertinoIcons.check_mark
                                    : CupertinoIcons.add,
                            size: 18.sp,
                            color: widget.isOutOfStock
                                ? AppColors.lightGreyText
                                : AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
