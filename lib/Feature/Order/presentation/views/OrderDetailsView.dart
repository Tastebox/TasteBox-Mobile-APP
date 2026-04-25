import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';
import 'package:tasteify/Feature/Cart/ViewModel/cubit/cart_cubit.dart';
import 'package:tasteify/Feature/Order/presentation/viewModel/cubit/order_cubit.dart';
import 'package:tasteify/Feature/address/presentation/screens/addressesView.dart';
import 'package:tasteify/Feature/address/viewModel/cubit/address_cubit.dart';
import 'package:tasteify/Feature/address/viewModel/model/addressModel.dart';
import 'package:tasteify/root.dart';

class OrderDetailsView extends StatefulWidget {
  final int addressId;

  const OrderDetailsView({super.key, required this.addressId});

  @override
  State<OrderDetailsView> createState() => _OrderDetailsViewState();
}

class _OrderDetailsViewState extends State<OrderDetailsView> {
  String? _selectedPaymentMethod;
  AddressModel? _selectedAddress;
  final TextEditingController _notesController = TextEditingController();
  final double _deliveryFee = 30.0;

  @override
  void initState() {
    super.initState();
    context.read<OrderCubit>().getPaymentMethods();
    context.read<AddressCubit>().getAddresses();
    context.read<CartCubit>().getCart();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CustomAppBar(
        title: 'إتمام الطلب',
        showBackButton: true,
      ),
      body: BlocConsumer<OrderCubit, OrderState>(
        listener: (context, state) {
          if (state is CreateOrderSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم إنشاء الطلب بنجاح ✅'),
                backgroundColor: AppColors.success,
              ),
            );
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => const Root(),
              ),
              (route) => false,
            );
          }
          if (state is CreateOrderError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final isOrderLoading = state is CreateOrderLoading;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اختر العنوان:',
                  style: AppTextStyles.subtitleStyle.copyWith(fontSize: 18.sp),
                ),
                SizedBox(height: 12.h),

                BlocBuilder<AddressCubit, AddressState>(
                  builder: (context, addressState) {
                    if (addressState is AddressLoading) {
                      return const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primaryRed));
                    }
                    if (addressState is AddressLoaded) {
                      if (addressState.addresses.isEmpty) {
                        return Center(
                          child: Text(
                            'لا توجد عناوين مضافة',
                            style: AppTextStyles.bodyStyle,
                          ),
                        );
                      }

                      _selectedAddress ??= addressState.addresses.firstWhere(
                        (element) => element.isDefault,
                        orElse: () => addressState.addresses.first,
                      );

                      return Column(
                        children: addressState.addresses.map((address) {
                          final isSelected = _selectedAddress?.id == address.id;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedAddress = address),
                            child: Container(
                              margin: EdgeInsets.only(bottom: 12.h),
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryRed
                                      : AppColors.greyBorder,
                                  width: isSelected ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(12.r),
                                color: isSelected
                                    ? AppColors.lightRedBackground
                                    : Colors.white,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    isSelected
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_off,
                                    color: isSelected
                                        ? AppColors.primaryRed
                                        : AppColors.greyText,
                                  ),
                                  SizedBox(width: 16.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildAddressRow(
                                            'المنطقة :', address.city),
                                        _buildAddressRow(
                                            'الشارع :', address.street),
                                        _buildAddressRow(
                                            'مبنى :', address.buildingNumber),
                                        _buildAddressRow(
                                            'الدور :', address.floor),
                                        _buildAddressRow(
                                            'شقة :', address.apartment),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    }
                    return const SizedBox();
                  },
                ),

                SizedBox(height: 12.h),

                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AddressesView()),
                      );
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primaryRed,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      padding: EdgeInsets.symmetric(
                          horizontal: 32.w, vertical: 12.h),
                    ),
                    child: Text(
                      'إدارة العناوين',
                      style: AppTextStyles.bodyStyle.copyWith(
                        color: Colors.white,
                        fontSize: 16.sp,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                Text(
                  'طريقة الدفع:',
                  style: AppTextStyles.subtitleStyle.copyWith(fontSize: 18.sp),
                ),
                SizedBox(height: 12.h),

                if (state is PaymentMethodsLoading)
                  const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primaryRed)),

                if (state is PaymentMethodsSuccess)
                  ...state.paymentMethods.map((method) {
                    final isChosen = _selectedPaymentMethod == method.name;
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _selectedPaymentMethod = method.name),
                      child: Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isChosen
                                ? AppColors.primaryRed
                                : AppColors.greyBorder,
                            width: isChosen ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(12.r),
                          color: isChosen
                              ? AppColors.lightRedBackground
                              : Colors.white,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isChosen
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: isChosen
                                  ? AppColors.primaryRed
                                  : AppColors.greyText,
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              method.name,
                              style: AppTextStyles.bodyStyle
                                  .copyWith(fontSize: 15.sp),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                if (state is PaymentMethodsError)
                  Text(
                    state.error,
                    style: const TextStyle(color: AppColors.error),
                  ),

                SizedBox(height: 24.h),

                Text(
                  'ملاحظات إضافية:',
                  style: AppTextStyles.subtitleStyle.copyWith(fontSize: 18.sp),
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'اكتب ملاحظاتك هنا...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: const BorderSide(color: AppColors.greyBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: const BorderSide(color: AppColors.primaryRed),
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                BlocBuilder<CartCubit, CartState>(
                  builder: (context, cartState) {
                    if (cartState is CartLoaded) {
                      final total = cartState.cart.totalAmount;
                      return Column(
                        children: [
                          _buildPriceRow('رسوم التوصيل',
                              '${_deliveryFee.toStringAsFixed(1)} جم'),
                          SizedBox(height: 8.h),
                          _buildPriceRow(
                              'الإجمالي',
                              '${(total + _deliveryFee).toStringAsFixed(2)} جم',
                              isTotal: true),
                        ],
                      );
                    }
                    return const SizedBox();
                  },
                ),

                SizedBox(height: 40.h),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isOrderLoading
                        ? null
                        : () {
                            if (_selectedPaymentMethod == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('من فضلك اختر طريقة الدفع'),
                                  backgroundColor: AppColors.warning,
                                ),
                              );
                              return;
                            }
                            if (_selectedAddress == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('من فضلك اختر عنوان التوصيل'),
                                  backgroundColor: AppColors.warning,
                                ),
                              );
                              return;
                            }
                            context.read<OrderCubit>().createOrder(
                                  paymentMethod: _selectedPaymentMethod!,
                                  addressId: _selectedAddress!.id,
                                  notes: _notesController.text,
                                );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryRed,
                      disabledBackgroundColor: AppColors.paleRed,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                    ),
                    child: isOrderLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'تأكيد الطلب',
                            style: AppTextStyles.bodyStyle.copyWith(
                              color: Colors.white,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                SizedBox(height: 20.h),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddressRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyStyle.copyWith(
              color: AppColors.greyText,
              fontSize: 14.sp,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodyStyle.copyWith(
                fontSize: 14.sp,
                color: AppColors.blackText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: isTotal ? 17.sp : 15.sp,
            color: isTotal ? AppColors.blackText : AppColors.greyText,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        Text(
          amount,
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: isTotal ? 17.sp : 15.sp,
            color: isTotal ? AppColors.primaryRed : AppColors.blackText,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
