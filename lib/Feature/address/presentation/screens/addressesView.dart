import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/utils/colors.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';
import 'package:tasteify/Feature/address/presentation/widgets/addressItem.dart';
import 'package:tasteify/Feature/address/viewModel/cubit/address_cubit.dart';

class AddressesView extends StatelessWidget {
  const AddressesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddressCubit()..getAddresses(),
      child: Scaffold(
        appBar: const CustomAppBar(
          title: 'العناوين',
          showBackButton: true,
        ),
        body: Padding(
          padding: EdgeInsets.all(16.w),
          child: BlocBuilder<AddressCubit, AddressState>(
            builder: (context, state) {
              if (state is AddressLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is AddressFailure) {
                return Center(child: Text(state.errorMessage));
              }

              if (state is AddressLoaded) {
                if (state.addresses.isEmpty) {
                  return const Center(child: Text('مفيش عناوين'));
                }

                return ListView.builder(
                  itemCount: state.addresses.length,
                  itemBuilder: (context, index) {
                    final address = state.addresses[index];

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

                      onSetDefault: () {
                        context
                            .read<AddressCubit>()
                            .setDefaultAddress(address.id);
                      },

                      onDelete: () {
                        context
                            .read<AddressCubit>()
                            .deleteAddress(address.id);
                      },

                      onEdit: () {
                      },
                    );
                  },
                );
              }

              return const SizedBox();
            },
          ),
        ),

        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.primaryRed,
          onPressed: () {
          },
          child: const Icon(Icons.add, color: Colors.white,),
        ),
      ),
    );
  }
}