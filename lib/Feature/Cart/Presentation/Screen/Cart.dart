import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';
import 'package:tasteify/Feature/Cart/Presentation/widgets/CartItemCard.dart';
import 'package:tasteify/Feature/Cart/Presentation/widgets/CartStateWidgets.dart';
import 'package:tasteify/Feature/Cart/Presentation/widgets/CartSummary.dart';
import 'package:tasteify/Feature/Cart/ViewModel/cubit/cart_cubit.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CartCubit>().getCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const CustomAppBar(title: "السلة", showBackButton: false),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state is CartLoading) {
            return const CartLoadingWidget();
          }

          if (state is CartFailure) {
            return CartErrorWidget(
              errorMessage: state.errorMessage,
              onRetry: () => context.read<CartCubit>().getCart(),
            );
          }

          if (state is CartLoaded) {
            final cart = state.cart;

            if (cart.items.isEmpty) {
              return const CartEmptyWidget();
            }

            return Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.all(12.w),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, __) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return CartItemCard(item: item);
                    },
                  ),
                ),
                CartSummary(cart: cart),
              ],
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}
