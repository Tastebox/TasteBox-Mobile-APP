part of 'profile_cubit.dart';

sealed class ProfileState {}

final class ProfileInitial extends ProfileState {}

final class ProfileLoading extends ProfileState {}

final class ProfileLoaded extends ProfileState {
  final String userName;
  final String email;
  final String firstName;
  final String lastName;
  final String phoneNumber;

  ProfileLoaded({
    required this.userName,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
  });
}

final class ProfileFailure extends ProfileState {
  final String message;

  ProfileFailure(this.message);
}