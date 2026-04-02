import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Feature/Cart/ViewModel/cubit/cart_cubit.dart';
import 'package:tasteify/Feature/Favourite/ViewModel/Cubit/fav_cubit.dart';
import 'package:tasteify/Feature/productdetails/viewmodel/cubit/product_details_cubit.dart';

class ProductDetailsScreen extends StatefulWidget {
  final int categoryId;
  final int productId;

  const ProductDetailsScreen({
    super.key,
    required this.categoryId,
    required this.productId,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen>
    with SingleTickerProviderStateMixin {
  double quantity = 1;
  bool _isWeighed = false;

  late AnimationController _priceAnimController;
  late Animation<double> _priceScaleAnim;

  double get _step => _isWeighed ? 0.25 : 1.0;

  @override
  void initState() {
    super.initState();
    context.read<ProductDetailsCubit>().fetchProductDetails(
      widget.categoryId,
      widget.productId,
    );
    context.read<FavCubit>().getFav();
    context.read<CartCubit>().getCart();

    _priceAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _priceScaleAnim = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _priceAnimController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _priceAnimController.dispose();
    super.dispose();
  }

  void _animatePrice() {
    _priceAnimController.forward().then((_) => _priceAnimController.reverse());
  }

  String _formatQty(double q, String symbol) {
    final String num = q % 1 == 0 ? q.toInt().toString() : q.toString();
    return '$num $symbol';
  }

  String _formatPrice(double p) {
    return p % 1 == 0 ? p.toInt().toString() : p.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: MultiBlocListener(
        listeners: [
          BlocListener<CartCubit, CartState>(
            listenWhen: (_, c) =>
            c is AddToCartSuccess || c is AddToCartFailure,
            listener: (context, state) {
              if (state is AddToCartSuccess) {
                _showToast(context, 'تمت الإضافة للسلة ✓', Colors.green);
              } else if (state is AddToCartFailure) {
                _showToast(context, state.errorMessage, Colors.red);
              }
            },
          ),
          BlocListener<FavCubit, FavState>(
            listener: (context, state) {
              if (state is FavFailure) {
                _showToast(context, state.errorMessage, Colors.red);
              }
            },
          ),
        ],
        child: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
          builder: (context, state) {
            if (state is ProductDetailLoading) {
              return Center(
                child:
                CircularProgressIndicator(color: AppColors.primaryRed),
              );
            }
            if (state is ProductDetailFailure) {
              return _buildErrorState(context, state.error);
            }
            if (state is ProductDetailSuccess) {
              final product = state.product;
              _isWeighed = product.isWeighedProduct;

              final double minQty =
              (product.minOrderQty as num).toDouble();
              final double maxQty =
              (product.maxOrderQty as num).toDouble();
              final double stockQty =
              (product.quantityInStock as num).toDouble();
              final double effectiveMax =
              maxQty < stockQty ? maxQty : stockQty;

              return Stack(
                children: [
                  // ── scrollable content ──
                  CustomScrollView(
                    slivers: [
                      _buildHeroAppBar(context, product),
                      SliverToBoxAdapter(
                        child: _buildBottomSheet(
                            context, product, minQty, effectiveMax),
                      ),
                    ],
                  ),
                  // ── fixed CTA ──
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: _buildCTA(context, product),
                  ),
                ],
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }


  Widget _buildHeroAppBar(BuildContext context, dynamic product) {
    return SliverAppBar(
      expandedHeight: 380.h,
      pinned: true,
      stretch: true,
      backgroundColor: Colors.black,
      elevation: 0,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: EdgeInsets.all(8.w),
          decoration: const BoxDecoration(
            color: Colors.black38,
            shape: BoxShape.circle,
          ),
          child:
          const Icon(Icons.arrow_back, color: Colors.white, size: 20),
        ),
      ),
      actions: [
        BlocBuilder<FavCubit, FavState>(
          builder: (context, favState) {
            final bool isFav = favState is FavLoaded &&
                favState.favProduct.any((p) => p.id == product.id);
            return GestureDetector(
              onTap: () => isFav
                  ? context.read<FavCubit>().removeFromFav(product.id)
                  : context.read<FavCubit>().addToFav(product.id),
              child: Container(
                margin: EdgeInsets.all(8.w),
                decoration: const BoxDecoration(
                  color: Colors.black38,
                  shape: BoxShape.circle,
                ),
                padding: EdgeInsets.all(8.w),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    key: ValueKey(isFav),
                    color: isFav ? Colors.red[300] : Colors.white,
                    size: 20,
                  ),
                ),
              ),
            );
          },
        ),
        SizedBox(width: 8.w),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            // صورة المنتج
            Image.network(
              product.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFFD0CCC8),
                child: Icon(Icons.image_not_supported,
                    size: 60.sp, color: Colors.grey[400]),
              ),
            ),
            // gradient علشان يقرأ النص فوق الصورة
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.35),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withOpacity(0.82),
                  ],
                  stops: const [0.0, 0.25, 0.5, 1.0],
                ),
              ),
            ),

            // discount badge
            if (product.discountPercentage != null)
              Positioned(
                top: 90.h,
                right: 20.w,
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 12.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: AppColors.primaryRed,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(CupertinoIcons.tag_fill,
                          size: 11.sp, color: Colors.white),
                      SizedBox(width: 4.w),
                      Text(
                        product.discountPercentage!,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // اسم المنتج + status
            Positioned(
              bottom: 28.h,
              left: 20.w,
              right: 20.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.25,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Container(
                        width: 7.w,
                        height: 7.h,
                        decoration: BoxDecoration(
                          color: product.quantityInStock > 0
                              ? const Color(0xFF4CDA6E)
                              : Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        product.quantityInStock > 0
                            ? 'متوفر · ${product.quantityInStock} ${product.unitSymbol}'
                            : 'غير متوفر',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Colors.white70,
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
    );
  }

  // ══════════════════════════════════════════
  //  Bottom sheet — السعر + الكمية + الوصف
  // ══════════════════════════════════════════
  Widget _buildBottomSheet(BuildContext context, dynamic product,
      double minQty, double effectiveMax) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // pill handle
          Center(
            child: Container(
              margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
              width: 38.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFFE0DED9),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),

          Padding(
            padding:
            EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── السعر ──
                BlocBuilder<CartCubit, CartState>(
                  builder: (context, cartState) {
                    final bool inCart = cartState is CartLoaded &&
                        cartState.cart.items
                            .any((i) => i.productId == product.id);
                    final double total = product.finalPrice * quantity;
                    final bool showTotal = quantity != 1.0;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // سعر + إجمالي
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // سعر الوحدة
                            Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'سعر الوحدة',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey[500],
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Row(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      _formatPrice(product.finalPrice),
                                      style: TextStyle(
                                        fontSize: 28.sp,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryRed,
                                        height: 1,
                                      ),
                                    ),
                                    Padding(
                                      padding:
                                      EdgeInsets.only(bottom: 3.h, left: 4.w),
                                      child: Text(
                                        'جنيه / ${product.unitSymbol}',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: Colors.grey[500],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (product.discountedPrice != null)
                                  Text(
                                    '${_formatPrice(product.unitPrice)} جنيه',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.grey[400],
                                      decoration:
                                      TextDecoration.lineThrough,
                                    ),
                                  ),
                              ],
                            ),

                            // الإجمالي
                            if (showTotal)
                              ScaleTransition(
                                scale: _priceScaleAnim,
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'الإجمالي',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      '${_formatPrice(total)} جنيه',
                                      style: TextStyle(
                                        fontSize: 24.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                        height: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),

                        SizedBox(height: 20.h),
                        Divider(
                            color: const Color(0xFFF0EDE9), height: 1),
                        SizedBox(height: 20.h),

                        // ── الكمية ──
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'الكمية',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                if (_isWeighed)
                                  Text(
                                    'خطوة 0.25 ${product.unitSymbol}',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: Colors.grey[400],
                                    ),
                                  ),
                              ],
                            ),

                            // stepper pill
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F2EF),
                                borderRadius:
                                BorderRadius.circular(30.r),
                              ),
                              padding: EdgeInsets.all(4.w),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _stepBtn(
                                    icon: Icons.remove,
                                    enabled: !inCart &&
                                        quantity > minQty,
                                    onTap: () {
                                      setState(() {
                                        quantity = (quantity - _step)
                                            .clamp(minQty, effectiveMax);
                                      });
                                      _animatePrice();
                                    },
                                  ),
                                  SizedBox(
                                    width: 72.w,
                                    child: Text(
                                      _formatQty(
                                          quantity, product.unitSymbol),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                        color: inCart
                                            ? Colors.grey
                                            : Colors.black87,
                                      ),
                                    ),
                                  ),
                                  _stepBtn(
                                    icon: Icons.add,
                                    enabled: !inCart &&
                                        quantity < effectiveMax,
                                    onTap: () {
                                      setState(() {
                                        quantity = (quantity + _step)
                                            .clamp(minQty, effectiveMax);
                                      });
                                      _animatePrice();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 20.h),
                        Divider(
                            color: const Color(0xFFF0EDE9), height: 1),
                        SizedBox(height: 20.h),

                        // ── الوصف ──
                        if (product.description.isNotEmpty) ...[
                          Row(
                            children: [
                              Container(
                                width: 3.w,
                                height: 18.h,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryRed,
                                  borderRadius:
                                  BorderRadius.circular(2.r),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'الوصف',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            product.description,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: Colors.grey[600],
                              height: 1.75,
                            ),
                          ),
                        ],

                        SizedBox(height: 120.h),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── stepper button ──
  Widget _stepBtn({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 36.w,
        height: 36.h,
        decoration: BoxDecoration(
          color: enabled ? AppColors.primaryRed : Colors.grey[200],
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 16.sp,
          color: enabled ? Colors.white : Colors.grey[400],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════
  //  CTA — إضافة للسلة
  // ══════════════════════════════════════════
  Widget _buildCTA(BuildContext context, dynamic product) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cartState) {
        final bool isInCart = cartState is CartLoaded &&
            cartState.cart.items
                .any((i) => i.productId == product.id);
        final double total = product.finalPrice * quantity;

        return Container(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(
                color: const Color(0xFFF0EDE9),
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            child: SizedBox(
              width: double.infinity,
              height: 52.h,
              child: ElevatedButton(
                onPressed: (product.quantityInStock > 0 && !isInCart)
                    ? () => context
                    .read<CartCubit>()
                    .addToCart(product.id, quantity)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  isInCart ? Colors.green : AppColors.primaryRed,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                  isInCart ? Colors.green : Colors.grey[300],
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26.r),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isInCart
                          ? Icons.check_circle_outline
                          : Icons.shopping_bag_outlined,
                      size: 18.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      isInCart
                          ? 'تم الإضافة للسلة'
                          : product.quantityInStock > 0
                          ? 'إضافة للسلة · ${_formatPrice(total)} جنيه'
                          : 'غير متوفر',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ══════════════════════════════════════════
  //  Error state
  // ══════════════════════════════════════════
  Widget _buildErrorState(BuildContext context, String error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 56.sp, color: Colors.red),
            SizedBox(height: 16.h),
            Text('حدث خطأ في تحميل التفاصيل',
                style: TextStyle(fontSize: 15.sp)),
            SizedBox(height: 8.h),
            Text(error,
                style:
                TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
                textAlign: TextAlign.center),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: () =>
                  context.read<ProductDetailsCubit>().fetchProductDetails(
                    widget.categoryId,
                    widget.productId,
                  ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryRed,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r)),
              ),
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  void _showToast(BuildContext context, String msg, Color color) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(12.w),
      ),
    );
  }
}