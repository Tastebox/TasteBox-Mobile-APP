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
      backgroundColor: AppColors.white,
      appBar: const CustomAppBar(
        title: 'إتمام الطلب',
        showBackButton: true,
      ),
      body: BlocConsumer<OrderCubit, OrderState>(
        listener: (context, state) {
          if (state is CreateOrderSuccess) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تم إرسال طلبك بنجاح ',
                    style: AppTextStyles.bodyStyle
                        .copyWith(color: AppColors.white, fontSize: 13.sp)),
                backgroundColor: AppColors.success,
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r)),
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
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error,
                    style: AppTextStyles.bodyStyle
                        .copyWith(color: AppColors.white, fontSize: 13.sp)),
                backgroundColor: AppColors.error,
                duration: const Duration(seconds: 3),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r)),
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
                _buildSectionHeader('عنوان التوصيل'),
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
                        return _buildEmptyState('لا توجد عناوين مضافة');
                      }

                      _selectedAddress ??= addressState.addresses.firstWhere(
                        (element) => element.isDefault,
                        orElse: () => addressState.addresses.first,
                      );

                      return Column(
                        children: addressState.addresses.map((address) {
                          final isSelected = _selectedAddress?.id == address.id;
                          return _buildAddressCard(address, isSelected);
                        }).toList(),
                      );
                    }
                    return const SizedBox();
                  },
                ),

                SizedBox(height: 12.h),
                Center(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AddressesView()),
                      );
                    },
                    icon: Icon(Icons.add_location_alt_outlined,
                        size: 20.sp, color: AppColors.white),
                    label: Text(
                      'إدارة العناوين',
                      style: AppTextStyles.bodyStyle.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryRed,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.r)),
                      padding: EdgeInsets.symmetric(
                          horizontal: 32.w, vertical: 12.h),
                      elevation: 2,
                    ),
                  ),
                ),

                SizedBox(height: 24.h),
                _buildSectionHeader('طريقة الدفع'),
                SizedBox(height: 12.h),

                if (state is PaymentMethodsLoading)
                  const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primaryRed)),

                if (state is PaymentMethodsSuccess)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 12.h,
                      childAspectRatio: 2.2,
                    ),
                    itemCount: state.paymentMethods.length,
                    itemBuilder: (context, index) {
                      final method = state.paymentMethods[index];
                      final isChosen = _selectedPaymentMethod == method.name;
                      return _buildPaymentMethodCard(method, isChosen);
                    },
                  ),

                if (state is PaymentMethodsError)
                  _buildErrorText(state.error),

                SizedBox(height: 24.h),
                _buildSectionHeader('ملاحظات إضافية'),
                SizedBox(height: 12.h),
                TextField(
                  controller: _notesController,
                  maxLines: 2,
                  style: AppTextStyles.bodyStyle,
                  decoration: InputDecoration(
                    hintText: 'مثلاً: جرس الباب معطل، اترك الطلب عند الباب...',
                    hintStyle: AppTextStyles.hintStyle.copyWith(fontSize: 13.sp),
                    fillColor: AppColors.white,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: const BorderSide(color: AppColors.greyBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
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
                _buildSummarySection(),

                SizedBox(height: 32.h),
                _buildSubmitButton(isOrderLoading),
                SizedBox(height: 20.h),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTextStyles.subtitleStyle.copyWith(
        fontSize: 17.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.blackText,
      ),
    );
  }

  Widget _buildAddressCard(AddressModel address, bool isSelected) {
    return GestureDetector(
      onTap: () => setState(() => _selectedAddress = address),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(
            color: isSelected ? AppColors.primaryRed : AppColors.greyBorder,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                      color: AppColors.primaryRed.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryRed : AppColors.lightGrey,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_on_outlined,
                color: isSelected ? AppColors.white : AppColors.greyText,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${address.city}, ${address.street}',
                    style: AppTextStyles.bodyStyle
                        .copyWith(fontWeight: FontWeight.bold, fontSize: 15.sp),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'مبنى ${address.buildingNumber}، دور ${address.floor}، شقة ${address.apartment}',
                    style: AppTextStyles.bodyStyle
                        .copyWith(color: AppColors.greyText, fontSize: 13.sp),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle,
                  color: AppColors.primaryRed, size: 24.sp),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodCard(dynamic method, bool isChosen) {
    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMethod = method.name),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: isChosen ? AppColors.primaryRed : AppColors.white,
          border: Border.all(
            color: isChosen ? AppColors.primaryRed : AppColors.greyBorder,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: isChosen
              ? [
                  BoxShadow(
                      color: AppColors.primaryRed.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4))
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getPaymentIcon(method.name),
              color: isChosen ? AppColors.white : AppColors.primaryRed,
              size: 20.sp,
            ),
            SizedBox(width: 8.w),
            Flexible(
              child: Text(
                method.name,
                style: AppTextStyles.bodyStyle.copyWith(
                  fontSize: 14.sp,
                  fontWeight: isChosen ? FontWeight.bold : FontWeight.w500,
                  color: isChosen ? AppColors.white : AppColors.blackText,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getPaymentIcon(String methodName) {
    if (methodName.contains('كاش') || methodName.contains('Cash')) {
      return Icons.payments_outlined;
    } else if (methodName.contains('بطاقة') || methodName.contains('Card')) {
      return Icons.credit_card_outlined;
    } else if (methodName.contains('محفظة') || methodName.contains('Wallet')) {
      return Icons.account_balance_wallet_outlined;
    }
    return Icons.payment_outlined;
  }

  Widget _buildSummarySection() {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cartState) {
        if (cartState is CartLoaded) {
          final total = cartState.cart.totalAmount;
          return Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.greyBorder),
            ),
            child: Column(
              children: [
                _buildPriceRow(
                    'إجمالي المنتجات', '${total.toStringAsFixed(2)} جم'),
                SizedBox(height: 12.h),
                _buildPriceRow(
                    'رسوم التوصيل', '${_deliveryFee.toStringAsFixed(2)} جم'),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: const Divider(color: AppColors.lightGrey),
                ),
                _buildPriceRow(
                  'المبلغ الإجمالي',
                  '${(total + _deliveryFee).toStringAsFixed(2)} جم',
                  isTotal: true,
                ),
              ],
            ),
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildSubmitButton(bool isLoading) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryRed.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading
            ? null
            : () {
                if (_selectedPaymentMethod == null) {
                  _showWarning('من فضلك اختر طريقة الدفع');
                  return;
                }
                if (_selectedAddress == null) {
                  _showWarning('من فضلك اختر عنوان التوصيل');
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
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                    color: AppColors.white, strokeWidth: 2.5))
            : Text(
                'تأكيد الطلب الآن',
                style: AppTextStyles.bodyStyle.copyWith(
                  color: AppColors.white,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  void _showWarning(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: AppTextStyles.bodyStyle
                .copyWith(color: AppColors.white, fontSize: 13.sp)),
        backgroundColor: AppColors.warning,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 20.h),
        child: Text(message,
            style: AppTextStyles.bodyStyle.copyWith(color: AppColors.greyText)),
      ),
    );
  }

  Widget _buildErrorText(String error) {
    return Text(
      error,
      style: AppTextStyles.bodyStyle.copyWith(color: AppColors.error),
    );
  }

  Widget _buildPriceRow(String label, String amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: isTotal ? 16.sp : 14.sp,
            color: isTotal ? AppColors.blackText : AppColors.greyText,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        Text(
          amount,
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: isTotal ? 18.sp : 15.sp,
            color: isTotal ? AppColors.primaryRed : AppColors.blackText,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
