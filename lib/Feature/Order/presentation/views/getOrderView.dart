import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';
import 'package:tasteify/Feature/Order/presentation/viewModel/cubit/order_cubit.dart';
import 'package:tasteify/Feature/Order/presentation/viewModel/model/order_model.dart';

class GetOrderView extends StatefulWidget {
  final int orderId;
  const GetOrderView({super.key, required this.orderId});

  @override
  State<GetOrderView> createState() => _GetOrderViewState();
}

class _GetOrderViewState extends State<GetOrderView> {
  @override
  void initState() {
    super.initState();
    context.read<OrderCubit>().getOrderById(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: 'تفاصيل الطلب #${widget.orderId}',
        showBackButton: true,
      ),
      body: BlocBuilder<OrderCubit, OrderState>(
        builder: (context, state) {
          if (state is GetOrderByIdLoading) {
            return const Center(
              child: CircularProgressIndicator(
                  color: AppColors.primaryRed),
            );
          }

          if (state is GetOrderByIdError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      color: AppColors.error, size: 60.sp),
                  SizedBox(height: 16.h),
                  Text(state.error,
                      style: AppTextStyles.bodyStyle),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: () => context
                        .read<OrderCubit>()
                        .getOrderById(widget.orderId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryRed,
                    ),
                    child: Text('إعادة المحاولة',
                        style: AppTextStyles.bodyStyle
                            .copyWith(color: Colors.white)),
                  ),
                ],
              ),
            );
          }

          if (state is GetOrderByIdSuccess) {
            final order = state.order;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                  horizontal: 16.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── بطاقة معلومات الطلب ──────────────────
                  _SectionCard(
                    title: 'معلومات الطلب',
                    child: Column(
                      children: [
                        _InfoRow(
                          label: 'رقم الطلب:',
                          value: '#${order.id}',
                        ),
                        _InfoRow(
                          label: 'طريقة الدفع:',
                          value: order.paymentMethod,
                        ),
                        _InfoRow(
                          label: 'التاريخ:',
                          value: DateFormat('yyyy/MM/dd – hh:mm a')
                              .format(order.createdAt),
                        ),
                        _InfoRow(
                          label: 'الحالة:',
                          value: _statusLabel(order.status),
                          valueColor: _statusColor(order.status),
                        ),
                        if (order.notes != null &&
                            order.notes!.isNotEmpty)
                          _InfoRow(
                              label: 'ملاحظات:',
                              value: order.notes!),
                      ],
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // ── المنتجات ─────────────────────────────
                  _SectionCard(
                    title: 'المنتجات',
                    child: Column(
                      children: order.items
                          .map((item) => _OrderItemRow(item: item))
                          .toList(),
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // ── الإجمالي ─────────────────────────────
                  _SectionCard(
                    title: 'الإجمالي',
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Text('إجمالي الطلب:',
                            style: AppTextStyles.bodyStyle
                                .copyWith(fontSize: 16.sp)),
                        Text(
                          '${order.totalPrice.toStringAsFixed(2)} جم',
                          style: AppTextStyles.bodyStyle.copyWith(
                            color: AppColors.primaryRed,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── زر الإلغاء ────────────────────────────
                  if (order.status.toLowerCase() == 'pending') ...[
                    SizedBox(height: 24.h),
                    BlocBuilder<OrderCubit, OrderState>(
                      builder: (context, cancelState) {
                        final isCancelling =
                        cancelState is CancelOrderLoading;
                        return SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isCancelling
                                ? null
                                : () => context
                                .read<OrderCubit>()
                                .cancelOrder(order.id),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                              AppColors.primaryRed,
                              disabledBackgroundColor:
                              AppColors.paleRed,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(30.r),
                              ),
                              padding: EdgeInsets.symmetric(
                                  vertical: 14.h),
                            ),
                            child: isCancelling
                                ? const CircularProgressIndicator(
                                color: Colors.white)
                                : Text(
                              'إلغاء الطلب',
                              style: AppTextStyles.bodyStyle
                                  .copyWith(
                                color: Colors.white,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],

                  SizedBox(height: 20.h),
                ],
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      case 'pending':
        return AppColors.warning;
      default:
        return AppColors.info;
    }
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return 'تم التوصيل';
      case 'cancelled':
        return 'ملغي';
      case 'pending':
        return 'قيد الانتظار';
      case 'processing':
        return 'جاري التجهيز';
      default:
        return status;
    }
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.greyBorder),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: AppTextStyles.subtitleStyle
                  .copyWith(fontSize: 16.sp)),
          Divider(color: AppColors.greyBorder, height: 20.h),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _InfoRow(
      {required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTextStyles.bodyStyle
                  .copyWith(color: AppColors.greyText, fontSize: 14.sp)),
          Text(value,
              style: AppTextStyles.bodyStyle.copyWith(
                  color: valueColor ?? AppColors.blackText,
                  fontSize: 14.sp)),
        ],
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  final OrderItem item;
  const _OrderItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Expanded(
            child: Text(item.productName,
                style: AppTextStyles.bodyStyle
                    .copyWith(fontSize: 14.sp)),
          ),
          Text('× ${item.quantity}',
              style: AppTextStyles.bodyStyle.copyWith(
                  color: AppColors.greyText, fontSize: 13.sp)),
          SizedBox(width: 16.w),
          Text(
            '${(item.price * item.quantity).toStringAsFixed(2)} جم',
            style: AppTextStyles.bodyStyle.copyWith(
                color: AppColors.primaryRed, fontSize: 14.sp),
          ),
        ],
      ),
    );
  }
}

