import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/cache/cache_helper.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';
import 'package:tasteify/Feature/address/presentation/screens/addressesView.dart';
import 'package:tasteify/Feature/address/viewModel/cubit/address_cubit.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  String fullName = '';
  String email = '';
  String phone = '';
  String defaultAddress = '';

  @override
  void initState() {
    super.initState();

    String firstName = CacheHelper().getData(key: 'firstName') ?? '';
    String lastName = CacheHelper().getData(key: 'lastName') ?? '';

    fullName = '$firstName $lastName';
    email = CacheHelper().getData(key: 'email') ?? '';
    phone = CacheHelper().getData(key: 'phone') ?? '---';

    _loadDefaultAddress();
  }

  Future<void> _loadDefaultAddress() async {
    final cubit = context.read<AddressCubit>();
    await cubit.getAddresses(refresh: true);

    final state = cubit.state;
    if (state is AddressLoaded) {
      final addresses = state.addresses;
      final def = addresses.where((a) => a.isDefault).firstOrNull;
      if (mounted) {
        setState(() {
          defaultAddress = def != null
              ? '${def.street}، ${def.city}'
              : addresses.isNotEmpty
              ? '${addresses.first.street}، ${addresses.first.city}'
              : 'لا يوجد عنوان افتراضي';
        });
      }
    }
  }

  Future<void> _openAddresses() async {
    final cubit = context.read<AddressCubit>();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: const AddressesView(),
        ),
      ),
    );

    // بعد الرجوع نحدث العنوان الافتراضي
    if (mounted) await _loadDefaultAddress();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'الملف الشخصي',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
        child: Column(
          children: [
            _buildInfoContainer([
              _buildInfoItem(
                icon: Icons.person_outline,
                label: 'الاسم الكامل',
                value: fullName,
              ),
              _buildDivider(),
              _buildInfoItem(
                icon: Icons.email_outlined,
                label: 'البريد الإلكتروني',
                value: email,
              ),
              _buildDivider(),
              _buildInfoItem(
                icon: Icons.phone_android_outlined,
                label: 'رقم الهاتف',
                value: phone,
              ),
            ]),

            SizedBox(height: 16.h),

            _buildAddressItem(context: context),

            SizedBox(height: 40.h),

            SizedBox(
              width: double.infinity,
              height: 55.h,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'تعديل البيانات',
                  style: AppTextStyles.bodyStyle.copyWith(
                    color: Colors.white,
                    fontSize: 18.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoContainer(List<Widget> children) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20.r),
      elevation: 4,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
        ),
        child: Column(
          children: children
              .map((e) => Padding(
            padding: EdgeInsets.symmetric(vertical: 2.h),
            child: e,
          ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: AppColors.softRed.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryRed,
              size: 22.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.bodyStyle.copyWith(
                  color: AppColors.greyText,
                  fontSize: 12.sp,
                ),
              ),
              Text(
                value,
                style: AppTextStyles.bodyStyle.copyWith(
                  fontSize: 15.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddressItem({required BuildContext context}) {
    return InkWell(
      borderRadius: BorderRadius.circular(16.r),
      onTap: _openAddresses,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: AppColors.softRed.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.location_on_outlined,
                color: AppColors.primaryRed,
                size: 22.sp,
              ),
            ),
            SizedBox(width: 16.w),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'العنوان الافتراضي',
                    style: AppTextStyles.bodyStyle.copyWith(
                      color: AppColors.greyText,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  defaultAddress.isEmpty
                      ? SizedBox(
                    height: 14.h,
                    width: 120.w,
                    child: LinearProgressIndicator(
                      color: AppColors.primaryRed,
                      backgroundColor:
                      AppColors.softRed.withOpacity(0.2),
                    ),
                  )
                      : Text(
                    defaultAddress,
                    style: AppTextStyles.bodyStyle.copyWith(
                      fontSize: 15.sp,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons.arrow_forward_ios,
              size: 16.sp,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 60.w,
      endIndent: 16.w,
      color: Colors.black.withOpacity(0.05),
    );
  }
}