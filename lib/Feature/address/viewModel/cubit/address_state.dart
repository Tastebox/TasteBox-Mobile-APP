part of 'address_cubit.dart';

@immutable
sealed class AddressState {}

final class AddressInitial extends AddressState {}

final class AddressLoading extends AddressState {}

final class AddressLoaded extends AddressState {
  final List<AddressModel> addresses;

  AddressLoaded({required this.addresses});
}

final class AddressFailure extends AddressState {
  final String errorMessage;

  AddressFailure({required this.errorMessage});
}