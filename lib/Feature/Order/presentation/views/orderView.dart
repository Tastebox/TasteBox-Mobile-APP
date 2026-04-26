import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';
import 'package:tasteify/Core/widgets/custom_dialog.dart';
import 'package:tasteify/Feature/Order/presentation/viewModel/cubit/order_cubit.dart';
import 'package:tasteify/Feature/Order/presentation/viewModel/model/order_model.dart';
import 'package:tasteify/Feature/Order/presentation/views/getOrderView.dart';

class OrderView extends StatefulWidget {
  const OrderView({super.key});

  @override
  State<OrderView> createState() => _OrderViewState();
}

class _OrderViewState extends State<OrderView> {
  @override
  void initState() {
    super.initState();
    context.read<OrderCubit>().getOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const CustomAppBar(
        title: 'طلباتي',
        showBackButton: true,
      ),
      body: BlocListener<OrderCubit, OrderState>(
        listener: (context, state) {
          if (state is CancelOrderSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم إلغاء الطلب بنجاح'),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        child: BlocBuilder<OrderCubit, OrderState>(
          buildWhen: (previous, current) {
            return current is GetOrdersLoading ||
                current is GetOrdersSuccess ||
                current is GetOrdersError;
          },
          builder: (context, state) {
            if (state is GetOrdersLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primaryRed),
              );
            }

            if (state is GetOrdersError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline,
                        color: AppColors.error, size: 60.sp),
                    SizedBox(height: 16.h),
                    Text(state.error, style: AppTextStyles.bodyStyle),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      onPressed: () => context.read<OrderCubit>().getOrders(),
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

            if (state is GetOrdersSuccess) {
              if (state.orders.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined,
                          size: 80.sp, color: AppColors.greyText),
                      SizedBox(height: 16.h),
                      Text('لا توجد طلبات حتى الآن',
                          style: AppTextStyles.subtitleStyle
                              .copyWith(color: AppColors.greyText)),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColors.primaryRed,
                onRefresh: () => context.read<OrderCubit>().getOrders(),
                child: ListView.separated(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                  itemCount: state.orders.length,
                  separatorBuilder: (_, __) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final order = state.orders[index];
                    return _OrderCard(order: order);
                  },
                ),
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<OrderCubit>(),
              child: GetOrderView(orderId: order.id),
            ),
          ),
        );
        if (context.mounted) {
          context.read<OrderCubit>().getOrders();
        }
      },
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.greyBorder),
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'طلب #${order.id}',
                  style: AppTextStyles.subtitleStyle.copyWith(fontSize: 16.sp),
                ),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: _statusColor(order.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: _statusColor(order.status)),
                  ),
                  child: Text(
                    _statusLabel(order.status),
                    style: AppTextStyles.bodyStyle.copyWith(
                      color: _statusColor(order.status),
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              DateFormat('yyyy/MM/dd – hh:mm a').format(order.createdAt),
              style: AppTextStyles.bodyStyle
                  .copyWith(color: AppColors.greyText, fontSize: 12.sp, fontWeight: FontWeight.normal),
            ),
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.itemsCount} منتج',
                  style: AppTextStyles.bodyStyle.copyWith(fontSize: 13.sp, fontWeight: FontWeight.normal),
                ),
                Text(
                  '${order.totalPrice.toStringAsFixed(2)} جم',
                  style: AppTextStyles.bodyStyle.copyWith(
                    color: AppColors.primaryRed,
                    fontSize: 15.sp,
                  ),
                ),
              ],
            ),
            if (order.status.toLowerCase() == 'pending') ...[
              SizedBox(height: 12.h),
              BlocBuilder<OrderCubit, OrderState>(
                builder: (context, state) {
                  final isCancelling = state is CancelOrderLoading;
                  return SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: isCancelling
                          ? null
                          : () {
                              showCustomDialog(
                                context: context,
                                title: 'إلغاء الطلب',
                                content:
                                    'هل أنت متأكد من رغبتك في إلغاء هذا الطلب؟',
                                confirmText: 'نعم، إلغاء',
                                onConfirm: () {
                                  context
                                      .read<OrderCubit>()
                                      .cancelOrder(order.id);
                                  context.read<OrderCubit>().getOrders();
                                },
                              );
                            },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primaryRed),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                      ),
                      child: isCancelling
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: AppColors.primaryRed))
                          : Text(
                              'إلغاء الطلب',
                              style: AppTextStyles.bodyStyle.copyWith(
                                color: AppColors.primaryRed,
                                fontSize: 14.sp,
                              ),
                            ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
