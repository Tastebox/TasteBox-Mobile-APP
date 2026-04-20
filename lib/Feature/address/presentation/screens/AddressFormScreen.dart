import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/appText.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';
import 'package:tasteify/Feature/address/viewModel/cubit/address_cubit.dart';
import 'package:tasteify/Feature/address/viewModel/model/addressModel.dart';

class AddressFormScreen extends StatefulWidget {
  final AddressModel? address;

  const AddressFormScreen({super.key, this.address});

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool loading = false;

  final street = TextEditingController();
  final city = TextEditingController();
  final state = TextEditingController();
  final zip = TextEditingController();
  final building = TextEditingController();
  final floor = TextEditingController();
  final apartment = TextEditingController();
  final landmark = TextEditingController();
  final phone = TextEditingController();

  bool isDefault = false;

  @override
  void initState() {
    super.initState();
    if (widget.address != null) {
      final a = widget.address!;
      street.text = a.street;
      city.text = a.city;
      state.text = a.state;
      zip.text = a.zipCode;
      building.text = a.buildingNumber;
      floor.text = a.floor;
      apartment.text = a.apartment;
      landmark.text = a.landmark;
      phone.text = a.phoneNumber;
      isDefault = a.isDefault;
    }
  }

  @override
  void dispose() {
    street.dispose();
    city.dispose();
    state.dispose();
    zip.dispose();
    building.dispose();
    floor.dispose();
    apartment.dispose();
    landmark.dispose();
    phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    final model = AddressModel(
      id: widget.address?.id ?? 0,
      street: street.text.trim(),
      city: city.text.trim(),
      state: state.text.trim(),
      zipCode: zip.text.trim(),
      buildingNumber: building.text.trim(),
      floor: floor.text.trim(),
      apartment: apartment.text.trim(),
      landmark: landmark.text.trim(),
      phoneNumber: phone.text.trim(),
      isDefault: isDefault,
    );

    final cubit = context.read<AddressCubit>();

    try {
      if (widget.address != null) {
        await cubit.updateAddress(widget.address!.id, model);
      } else {
        await cubit.addAddress(model);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: ${e.toString()}'),
            backgroundColor: AppColors.primaryRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.address != null;

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: CustomAppBar(
        title: isEdit ? 'تعديل العنوان' : 'إضافة عنوان',
        showBackButton: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _field(street, 'الشارع', Icons.location_on_outlined),
              _field(city, 'المدينة', Icons.location_city_outlined),
              _field(state, 'المحافظة', Icons.map_outlined),
              _field(zip, 'الرمز البريدي', Icons.markunread_mailbox_outlined),
              _field(building, 'رقم العمارة', Icons.apartment_outlined),
              _field(floor, 'الدور', Icons.layers_outlined),
              _field(apartment, 'الشقة', Icons.door_front_door_outlined),
              _field(landmark, 'علامة مميزة', Icons.flag_outlined,
                  required: false),
              _field(phone, 'رقم الهاتف', Icons.phone_outlined),

              // Default checkbox
              Container(
                margin: EdgeInsets.only(bottom: 12.h),
                decoration: BoxDecoration(
                  color: isDefault
                      ? AppColors.lightRedBackground
                      : AppColors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: isDefault
                        ? AppColors.lightRedBorder
                        : AppColors.greyBorder,
                  ),
                ),
                child: CheckboxListTile(
                  value: isDefault,
                  activeColor: AppColors.primaryRed,
                  checkColor: AppColors.white,
                  title: Text(
                    'تعيين كعنوان افتراضي',
                    style: AppTextStyles.bodyStyle.copyWith(
                      color: isDefault
                          ? AppColors.primaryRed
                          : AppColors.darkGreyText,
                      fontWeight:
                      isDefault ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  secondary: Icon(
                    Icons.home_outlined,
                    color:
                    isDefault ? AppColors.primaryRed : AppColors.greyText,
                  ),
                  onChanged: (v) => setState(() => isDefault = v!),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),

              SizedBox(height: 8.h),

              // Submit button
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: loading ? null : AppColors.redGradient,
                  color: loading ? AppColors.softRed : null,
                  borderRadius: BorderRadius.circular(14.r),
                  boxShadow: loading
                      ? null
                      : [
                    BoxShadow(
                      color: AppColors.redShadow,
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 55.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    onPressed: loading ? null : _submit,
                    child: loading
                        ? SizedBox(
                      width: 24.w,
                      height: 24.w,
                      child: const CircularProgressIndicator(
                        color: AppColors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                        : Text(
                      isEdit ? 'تحديث العنوان' : 'إضافة العنوان',
                      style: AppTextStyles.bodyStyle.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
      TextEditingController c,
      String label,
      IconData icon, {
        bool required = true,
      }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: TextFormField(
        controller: c,
        validator: required
            ? (v) =>
        (v == null || v.trim().isEmpty) ? 'هذا الحقل مطلوب' : null
            : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.primaryRed, size: 20.sp),
          filled: true,
          fillColor: AppColors.white,
          labelStyle: TextStyle(color: AppColors.greyText),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide:
            const BorderSide(color: AppColors.primaryRed, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(color: AppColors.greyBorder),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(color: AppColors.error),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(color: AppColors.error, width: 1.5),
          ),
        ),
      ),
    );
  }
}