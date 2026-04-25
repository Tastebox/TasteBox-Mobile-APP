import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/SearchField.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';
import 'package:tasteify/Core/widgets/ProductCard.dart';
import 'package:tasteify/Feature/Cart/ViewModel/cubit/cart_cubit.dart';
import 'package:tasteify/Feature/Favourite/ViewModel/Cubit/fav_cubit.dart';
import 'package:tasteify/Feature/productdetails/presentation/screens/ProductDetails.dart';
import 'package:tasteify/Feature/productdetails/viewmodel/cubit/products_cubit.dart';

class ProductsScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;

  const ProductsScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProductsCubit>().fetchCategoryProducts(widget.categoryId);
    context.read<FavCubit>().getFav();
    context.read<CartCubit>().getCart();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: widget.categoryName),
      body: BlocListener<CartCubit, CartState>(
        listenWhen: (previous, current) => 
            current is AddToCartSuccess || current is AddToCartFailure,
        listener: (context, state) {
          if (state is AddToCartSuccess) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تمت الإضافة للسلة بنجاح'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 1),
              ),
            );
          } else if (state is AddToCartFailure) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
        child: Padding(
          padding: EdgeInsets.all(8.w),
          child: Column(
            children: [
              const SearchField(),
              SizedBox(height: 16.h),
              Expanded(
                child: BlocBuilder<ProductsCubit, ProductsState>(
                  builder: (context, state) {
                    if (state is ProductsLoading) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryRed,
                        ),
                      );
                    } else if (state is ProductsSuccess) {
                      final products = state.products;

                      if (products.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.shopping_basket_outlined,
                                size: 80.sp,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                'لا توجد منتجات في هذه الفئة',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12.w,
                          mainAxisSpacing: 12.h,
                          mainAxisExtent: 180.h,
                          childAspectRatio: 0.7.w,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return BlocBuilder<FavCubit, FavState>(
                            builder: (context, favState) {
                              return BlocBuilder<CartCubit, CartState>(
                                builder: (context, cartState) {
                                  bool isFavorite = false;
                                  if (favState is FavLoaded) {
                                    isFavorite = favState.favProduct.any((p) => p.id == product.id);
                                  }

                                  bool isInCart = false;
                                  if (cartState is CartLoaded) {
                                    isInCart = cartState.cart.items.any((item) => item.productId == product.id);
                                  }

                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  ProductDetailsScreen(
                                                    categoryId: widget.categoryId,
                                                    productId: product.id,
                                                  )));
                                    },
                                    child: ProductCard(
                                      imagePath: product.imageUrl,
                                      productName: product.name,
                                      price: '${product.finalPrice.toStringAsFixed(0)} جنيه',
                                      discount: product.discountPercentage,
                                      isWeighedProduct: product.isWeighedProduct,
                                      unitSymbol: product.unitSymbol,
                                      isFavorite: isFavorite,
                                      isInCart: isInCart,
                                      isOutOfStock: product.quantityInStock <= 0,
                                      onAddPressed: () {
                                        if (isInCart) {
                                          context.read<CartCubit>().removeFromCartByProductId(product.id);
                                        } else {
                                          context.read<CartCubit>().addToCart(product.id, 1);
                                        }
                                      },
                                      onFavoritePressed: () {
                                        if (isFavorite) {
                                          context.read<FavCubit>().removeFromFav(product.id);
                                        } else {
                                          context.read<FavCubit>().addToFav(product.id);
                                        }
                                      },
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                      );
                    } else if (state is ProductsFailure) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 60.sp,
                              color: Colors.red,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'حدث خطأ في تحميل المنتجات',
                              style: TextStyle(fontSize: 14.sp),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              state.error,
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.grey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 16.h),
                            ElevatedButton(
                              onPressed: () {
                                context.read<ProductsCubit>().fetchCategoryProducts(widget.categoryId);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryRed,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('إعادة المحاولة'),
                            ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
