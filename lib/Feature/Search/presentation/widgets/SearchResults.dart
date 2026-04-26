import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/productCard.dart';
import 'package:tasteify/Feature/Cart/ViewModel/cubit/cart_cubit.dart';
import 'package:tasteify/Feature/Categories/ViewModel/model/CategoryWithProducts.dart';
import 'package:tasteify/Feature/Favourite/ViewModel/Cubit/fav_cubit.dart';
import 'package:tasteify/Feature/productdetails/presentation/screens/ProductDetails.dart';

class SearchResults extends StatelessWidget {
  final List<Product> products;

  const SearchResults({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return BlocListener<CartCubit, CartState>(
      listenWhen: (previous, current) =>
          current is AddToCartSuccess || current is AddToCartFailure,
      listener: (context, state) {
        if (state is AddToCartSuccess) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تمت الإضافة للسلة بنجاح',
                  style: AppTextStyles.bodyStyle
                      .copyWith(color: AppColors.white, fontSize: 13.sp)),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r)),
            ),
          );
        } else if (state is AddToCartFailure) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage,
                  style: AppTextStyles.bodyStyle
                      .copyWith(color: AppColors.white, fontSize: 13.sp)),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r)),
            ),
          );
        }
      },
      child: GridView.builder(
        itemCount: products.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          mainAxisExtent: 180.h,
        ),
        itemBuilder: (context, index) {
          final product = products[index];
          return BlocBuilder<FavCubit, FavState>(
            builder: (context, favState) {
              return BlocBuilder<CartCubit, CartState>(
                builder: (context, cartState) {
                  bool isFavorite = false;
                  if (favState is FavLoaded) {
                    isFavorite =
                        favState.favProduct.any((p) => p.id == product.id);
                  }

                  bool isInCart = false;
                  if (cartState is CartDataState) {
                    isInCart = cartState.cart.items
                        .any((item) => item.productId == product.id);
                  }

                  return ProductCard(
                    imagePath: product.imageUrl,
                    productName: product.name,
                    price: '${product.finalPrice.toStringAsFixed(0)} جنيه',
                    discount: product.discountPercentage,
                    isWeighedProduct: product.isWeighedProduct,
                    unitSymbol: product.unitSymbol,
                    isFavorite: isFavorite,
                    isInCart: isInCart,
                    isOutOfStock: product.quantityInStock <= 0,
                    onFavoritePressed: () {
                      if (isFavorite) {
                        context.read<FavCubit>().removeFromFav(product.id);
                      } else {
                        context.read<FavCubit>().addToFav(product.id);
                      }
                    },
                    onAddPressed: () {
                      if (isInCart) {
                        context
                            .read<CartCubit>()
                            .removeFromCartByProductId(product.id);
                      } else {
                        context.read<CartCubit>().addToCart(product.id, 1);
                      }
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
