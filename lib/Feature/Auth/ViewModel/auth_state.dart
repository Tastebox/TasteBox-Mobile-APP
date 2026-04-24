part of 'auth_cubit.dart';

@immutable
sealed class AuthState {}

final class AuthInitial extends AuthState {}

final class loginLoading extends AuthState {}

final class loginSuccess extends AuthState {
  final LoginResponse loginResponse;
  loginSuccess({required this.loginResponse});
}

final class loginError extends AuthState {
  final String error;
  loginError({required this.error});
}

final class RegisterLoading extends AuthState {}

final class RegisterSuccess extends AuthState {
  final String email;
  RegisterSuccess({required this.email});
}

final class RegisterError extends AuthState {
  final String error;
  RegisterError({required this.error});
}

final class VerifyEmailLoading extends AuthState {}

final class VerifyEmailSuccess extends AuthState {}

final class VerifyEmailError extends AuthState {
  final String error;
  VerifyEmailError({required this.error});
}

// ── Resend OTP ─────────────────────────────────────────
final class ResendOtpLoading extends AuthState {}

final class ResendOtpSuccess extends AuthState {}

final class ResendOtpError extends AuthState {
  final String error;
  ResendOtpError({required this.error});
}

// ── Forgot Password: Send OTP ──────────────────────────
final class ForgotPasswordSendOtpLoading extends AuthState {}

final class ForgotPasswordSendOtpSuccess extends AuthState {
  final String email;
  ForgotPasswordSendOtpSuccess({required this.email});
}

final class ForgotPasswordSendOtpError extends AuthState {
  final String error;
  ForgotPasswordSendOtpError({required this.error});
}

final class ForgotPasswordVerifyOtpLoading extends AuthState {}

final class ForgotPasswordVerifyOtpSuccess extends AuthState {
  final String email;
  final String resetToken;
  ForgotPasswordVerifyOtpSuccess({required this.email, required this.resetToken});
}

final class ForgotPasswordVerifyOtpError extends AuthState {
  final String error;
  ForgotPasswordVerifyOtpError({required this.error});
}

final class ResetPasswordLoading extends AuthState {}

final class ResetPasswordSuccess extends AuthState {}

final class ResetPasswordError extends AuthState {
  final String error;
  ResetPasswordError({required this.error});
}

final class LogoutLoading extends AuthState {}

final class LogoutSuccess extends AuthState {}

final class LogoutError extends AuthState {
  final String error;
  LogoutError({required this.error});
}