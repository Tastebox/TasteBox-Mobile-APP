import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custom_dialog.dart';
import 'package:tasteify/Feature/Cart/ViewModel/cubit/cart_cubit.dart';
import 'package:tasteify/Feature/Cart/ViewModel/Model/cartModel.dart';
import 'package:tasteify/Feature/Order/presentation/viewModel/cubit/order_cubit.dart';
import 'package:tasteify/Feature/Order/presentation/views/OrderDetailsView.dart';
import 'package:tasteify/Feature/address/viewModel/cubit/address_cubit.dart';

class CartSummary extends StatelessWidget {
  final CartModel cart;

  const CartSummary({super.key, required this.cart});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: _buildDecoration(),
      child: Column(
        children: [
          _SummaryRow(
            label: 'عدد المنتجات:',
            value: '${cart.itemsCount}',
          ),
          SizedBox(height: 6.h),
          _TotalRow(totalAmount: cart.totalAmount),
          SizedBox(height: 12.h),
          _ActionButtons(cart: cart),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  BoxDecoration _buildDecoration() {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      boxShadow: [
        BoxShadow(
          color: Colors.black12,
          blurRadius: 10,
          offset: const Offset(0, -2),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyStyle.copyWith(
            color: AppColors.greyText,
            fontSize: 14.sp,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  final double totalAmount;

  const _TotalRow({required this.totalAmount});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'الإجمالي:',
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          '${totalAmount.toStringAsFixed(2)} ج.م',
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.darkerRed,
          ),
        ),
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final CartModel cart;

  const _ActionButtons({required this.cart});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ClearCartButton(),
        SizedBox(width: 10.w),
        _CheckoutButton(),
      ],
    );
  }
}

class _ClearCartButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showCustomDialog(
          context: context,
          title: 'مسح السلة',
          content: 'هل أنت متأكد من رغبتك في حذف جميع المنتجات من السلة؟',
          confirmText: 'مسح الكل',
          onConfirm: () {
            context.read<CartCubit>().clearCart();
          },
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primaryRed),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(
          CupertinoIcons.trash,
          color: AppColors.primaryRed,
          size: 20.sp,
        ),
      ),
    );
  }
}

class _CheckoutButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          final addressState = context.read<AddressCubit>().state;
          int defaultAddressId = 0;

          if (addressState is AddressLoaded && addressState.addresses.isNotEmpty) {
            defaultAddressId = addressState.addresses.firstWhere(
              (element) => element.isDefault,
              orElse: () => addressState.addresses.first,
            ).id;
          }

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: context.read<OrderCubit>()),
                  BlocProvider.value(value: context.read<AddressCubit>()),
                  BlocProvider.value(value: context.read<CartCubit>()),
                ],
                child: OrderDetailsView(addressId: defaultAddressId),
              ),
            ),
          );
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          decoration: BoxDecoration(
            color: AppColors.darkerRed,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Center(
            child: Text(
              'تأكيد الطلب',
              style: AppTextStyles.bodyStyle.copyWith(
                color: AppColors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
