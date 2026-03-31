import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/widgets/ProductCard.dart';
import 'package:tasteify/Feature/Categories/ViewModel/model/CategoryWithProducts.dart';
import 'package:tasteify/Feature/Favourite/ViewModel/Cubit/fav_cubit.dart';

class SearchResults extends StatelessWidget {
  final List<Product> products;

  const SearchResults({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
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
            bool isFavorite = false;
            if (favState is FavLoaded) {
              isFavorite = favState.favProduct.any((p) => p.id == product.id);
            }
            return ProductCard(
              imagePath: product.imageUrl,
              productName: product.name,
              price: '${(product.discountedPrice ?? product.unitPrice).toStringAsFixed(2)} ج.م',
              discount: product.discountPercentage,
              isWeighedProduct: product.isWeighedProduct,
              unitSymbol: product.unitSymbol,
              isFavorite: isFavorite,
              onFavoritePressed: () {
                if (isFavorite) {
                  context.read<FavCubit>().removeFromFav(product.id);
                } else {
                  context.read<FavCubit>().addToFav(product.id);
                }
              },
              onAddPressed: () {},
            );
          },
        );
      },
    );
  }
}
