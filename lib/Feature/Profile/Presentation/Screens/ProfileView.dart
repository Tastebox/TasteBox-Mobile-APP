import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tasteify/Core/widgets/custAppBaar.dart';
import 'package:tasteify/Feature/Profile/Presentation/Widgets/EditProfileSheet.dart';
import 'package:tasteify/Feature/Profile/Presentation/Widgets/ProfileGlassCard.dart';
import 'package:tasteify/Feature/Profile/modelView/Cubit/profile_cubit.dart';
import 'package:tasteify/Feature/address/presentation/screens/addressesView.dart';
import 'package:tasteify/Feature/address/viewModel/cubit/address_cubit.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  String defaultAddress = '';

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    context.read<ProfileCubit>().loadCachedProfile();
    await _loadDefaultAddress();
  }

  Future<void> _loadDefaultAddress() async {
    final cubit = context.read<AddressCubit>();
    await cubit.getAddresses(refresh: true);

    final state = cubit.state;
    final def = _getDefaultAddressFromState(state);

    if (mounted) {
      setState(() {
        defaultAddress = def != null ? '${def.street}، ${def.city}' : 'لا يوجد عنوان';
      });
    }
  }

  dynamic _getDefaultAddressFromState(dynamic state) {
    if (state is AddressLoaded) {
      if (state.addresses.where((e) => e.isDefault).isNotEmpty) {
        return state.addresses.firstWhere((e) => e.isDefault);
      } else if (state.addresses.isNotEmpty) {
        return state.addresses.first;
      }
    }
    return null;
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

    if (mounted) await _loadDefaultAddress();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F6F6),
      appBar: const CustomAppBar(
        title: 'الملف الشخصي',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            _buildProfileSection(),
            SizedBox(height: 16.h),
            AddressCard(
              address: defaultAddress,
              onTap: _openAddresses,
            ),
            SizedBox(height: 30.h),
            EditButton(
              onPressed: () {
                final state = context.read<ProfileCubit>().state;
                if (state is ProfileLoaded) {
                  EditProfileSheet.show(context, state);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        if (state is ProfileLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ProfileLoaded) {
          return ProfileGlassCard(
            children: [
              ProfileInfoItemWidget(
                icon: Icons.person,
                title: 'الاسم',
                value: '${state.firstName} ${state.lastName}',
              ),
              const ProfileDivider(),
              ProfileInfoItemWidget(
                icon: Icons.email,
                title: 'الإيميل',
                value: state.email,
              ),
              const ProfileDivider(),
              ProfileInfoItemWidget(
                icon: Icons.phone,
                title: 'الهاتف',
                value: state.phoneNumber.isEmpty ? '---' : state.phoneNumber,
              ),
            ],
          );
        }

        if (state is ProfileFailure) {
          return Text(state.message);
        }

        return const SizedBox();
      },
    );
  }
}