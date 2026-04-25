
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';
import 'package:tasteify/Feature/Order/presentation/viewModel/cubit/order_cubit.dart';
import 'package:tasteify/Feature/Order/presentation/views/orderView.dart';

class OrderDetailsView extends StatefulWidget {
  final int addressId;

  const OrderDetailsView({super.key, required this.addressId});

  @override
  State<OrderDetailsView> createState() => _OrderDetailsViewState();
}

class _OrderDetailsViewState extends State<OrderDetailsView> {
  int _selectedDelivery = 1;

  String? _selectedPaymentMethod;

  @override
  void initState() {
    super.initState();
    context.read<OrderCubit>().getPaymentMethods();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CustomAppBar(
        title: 'التوصيل',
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
            // الانتقال لشاشة طلباتي بعد النجاح
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const OrderView()),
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
          final isLoading = state is CreateOrderLoading;

          return SingleChildScrollView(
            padding:
            EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اختر الطريقه:',
                  style: AppTextStyles.subtitleStyle
                      .copyWith(fontSize: 18.sp),
                ),
                SizedBox(height: 12.h),

                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedDelivery = 0),
                        child: _buildDeliveryOption(
                          text: 'استلام فرع',
                          isSelected: _selectedDelivery == 0,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedDelivery = 1),
                        child: _buildDeliveryOption(
                          text: 'توصيل للمنزل',
                          isSelected: _selectedDelivery == 1,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 24.h),

                Text(
                  'اختر العنوان:',
                  style: AppTextStyles.subtitleStyle
                      .copyWith(fontSize: 18.sp),
                ),
                SizedBox(height: 12.h),

                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    border:
                    Border.all(color: AppColors.greyBorder),
                    borderRadius:
                    BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24.w,
                        height: 24.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.primaryRed,
                              width: 2),
                        ),
                        child: Center(
                          child: Container(
                            width: 12.w,
                            height: 12.w,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primaryRed,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            _buildAddressRow(
                                'المنطقه :', 'ابو شاهين'),
                            _buildAddressRow(
                                'شارع :', 'اكتوبر'),
                            _buildAddressRow(
                                'تفاصيل :', 'بجوار الاسناوي'),
                            _buildAddressRow('الدور :', '1'),
                            _buildAddressRow('شقه :', '1'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 12.h),

                Center(
                  child: TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primaryRed,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(30.r),
                      ),
                      padding: EdgeInsets.symmetric(
                          horizontal: 32.w, vertical: 12.h),
                    ),
                    child: Text(
                      'تغيير العنوان؟',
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
                  style: AppTextStyles.subtitleStyle
                      .copyWith(fontSize: 18.sp),
                ),
                SizedBox(height: 12.h),

                if (state is PaymentMethodsLoading)
                  const Center(child: CircularProgressIndicator(
                      color: AppColors.primaryRed)),

                if (state is PaymentMethodsSuccess)
                  ...state.paymentMethods.map((method) {
                    final isChosen =
                        _selectedPaymentMethod == method.name;
                    return GestureDetector(
                      onTap: () => setState(
                              () => _selectedPaymentMethod = method.name),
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
                          borderRadius:
                          BorderRadius.circular(12.r),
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
                    style: TextStyle(color: AppColors.error),
                  ),

                SizedBox(height: 24.h),

                // ── رسوم التوصيل ──────────────────────────────
                _buildPriceRow('رسوم التوصيل', '30.0 جم'),
                SizedBox(height: 8.h),
                _buildPriceRow('الإجمالي', '38.10 جم',
                    isTotal: true),

                SizedBox(height: 40.h),

                // ── زر الاستمرار ──────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () {
                      if (_selectedPaymentMethod == null) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                                'من فضلك اختر طريقة الدفع'),
                            backgroundColor:
                            AppColors.warning,
                          ),
                        );
                        return;
                      }
                      context.read<OrderCubit>().createOrder(
                        paymentMethod:
                        _selectedPaymentMethod!,
                        addressId: widget.addressId,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryRed,
                      disabledBackgroundColor:
                      AppColors.paleRed,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(30.r),
                      ),
                      padding:
                      EdgeInsets.symmetric(vertical: 16.h),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(
                        color: Colors.white)
                        : Text(
                      'الاستمرار إلى الدفع',
                      style:
                      AppTextStyles.bodyStyle.copyWith(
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

  Widget _buildDeliveryOption(
      {required String text, required bool isSelected}) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            text,
            style: AppTextStyles.bodyStyle.copyWith(
              color: isSelected
                  ? AppColors.primaryRed
                  : AppColors.blackText,
              fontSize: 15.sp,
            ),
          ),
          SizedBox(width: 8.w),
          Icon(
            isSelected
                ? Icons.check_circle
                : Icons.circle_outlined,
            color: isSelected
                ? AppColors.primaryRed
                : AppColors.greyText,
            size: 22.sp,
          ),
        ],
      ),
    );
  }

  Widget _buildAddressRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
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

  Widget _buildPriceRow(String label, String amount,
      {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: isTotal ? 17.sp : 15.sp,
            color: isTotal
                ? AppColors.blackText
                : AppColors.greyText,
            fontWeight:
            isTotal ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        Text(
          amount,
          style: AppTextStyles.bodyStyle.copyWith(
            fontSize: isTotal ? 17.sp : 15.sp,
            color: isTotal
                ? AppColors.primaryRed
                : AppColors.blackText,
            fontWeight:
            isTotal ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}



