import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';
import 'package:tasteify/Core/widgets/custom_dialog.dart';
import 'package:tasteify/Feature/address/presentation/screens/AddressFormScreen.dart';
import 'package:tasteify/Feature/address/presentation/widgets/addressItem.dart';
import 'package:tasteify/Feature/address/viewModel/cubit/address_cubit.dart';
import 'package:tasteify/Feature/address/viewModel/model/addressModel.dart';

class AddressesView extends StatefulWidget {
  const AddressesView({super.key});

  @override
  State<AddressesView> createState() => _AddressesViewState();
}

class _AddressesViewState extends State<AddressesView> {
  @override
  void initState() {
    super.initState();
    context.read<AddressCubit>().getAddresses(refresh: true);
  }

  Future<void> _navigateToForm({AddressModel? address}) async {
    final cubit = context.read<AddressCubit>();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: AddressFormScreen(address: address),
        ),
      ),
    );

    if (mounted) cubit.getAddresses(refresh: true);
  }

  void _confirmDelete(BuildContext context, int id) {
    showCustomDialog(
      context: context,
      title: 'حذف العنوان',
      content: 'هل أنت متأكد من حذف هذا العنوان؟ لا يمكن التراجع عن هذا الإجراء.',
      confirmText: 'حذف',
      onConfirm: () async {
        await context.read<AddressCubit>().deleteAddress(id);
        if (context.mounted) {
          context.read<AddressCubit>().getAddresses(refresh: true);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const CustomAppBar(
        title: 'العناوين',
        showBackButton: true,
      ),
      body: BlocBuilder<AddressCubit, AddressState>(
        builder: (context, state) {
          if (state is AddressLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryRed),
            );
          }

          if (state is AddressFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      color: AppColors.primaryRed, size: 48.sp),
                  SizedBox(height: 12.h),
                  Text(
                    state.errorMessage,
                    style: AppTextStyles.bodyStyle
                        .copyWith(color: AppColors.primaryRed),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppColors.redGradient,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        padding: EdgeInsets.symmetric(
                            horizontal: 24.w, vertical: 12.h),
                      ),
                      onPressed: () =>
                          context.read<AddressCubit>().getAddresses(refresh: true),
                      child: Text(
                        'إعادة المحاولة',
                        style: AppTextStyles.bodyStyle
                            .copyWith(color: AppColors.white),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is AddressLoaded) {
            final addresses = state.addresses;

            if (addresses.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.location_off_outlined,
                        color: AppColors.paleRed, size: 64.sp),
                    SizedBox(height: 12.h),
                    Text(
                      'لا توجد عناوين مضافة',
                      style: AppTextStyles.bodyStyle.copyWith(
                        color: AppColors.greyText,
                        fontSize: 16.sp,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: EdgeInsets.all(16.w),
              itemCount: addresses.length,
              itemBuilder: (context, index) {
                final address = addresses[index];

                return AddressItem(
                  street: address.street,
                  city: address.city,
                  state: address.state,
                  buildingNumber: address.buildingNumber,
                  floor: address.floor,
                  apartment: address.apartment,
                  landmark: address.landmark,
                  phoneNumber: address.phoneNumber,
                  isDefault: address.isDefault,
                  onSetDefault: () async {
                    await context
                        .read<AddressCubit>()
                        .setDefaultAddress(address.id);
                    if (context.mounted) {
                      context.read<AddressCubit>().getAddresses(refresh: true);
                    }
                  },
                  onDelete: () => _confirmDelete(context, address.id),
                  onEdit: () => _navigateToForm(address: address),
                );
              },
            );
          }

          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryRed,
        onPressed: () => _navigateToForm(),
        child: const Icon(Icons.add, color: AppColors.white),
      ),
    );
  }
}
