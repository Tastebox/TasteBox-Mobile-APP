import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:meta/meta.dart';
import 'package:tasteify/Core/cache/cache_helper.dart';
import 'package:tasteify/Core/utils/constant.dart';
import 'package:tasteify/Feature/Auth/ViewModel/models/login.dart';
import 'package:tasteify/Feature/Notification/ViewModel/Cubit/notification_cubit.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final NotificationCubit notificationCubit;

  AuthCubit(this.notificationCubit) : super(AuthInitial());

  final _dio = Dio();

  final GoogleSignIn googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    serverClientId:
    '814009228342-u2drm61p4vk5jr13jgfvri858upq6a34.apps.googleusercontent.com',
  );

  static const _headers = {
    'Content-Type': 'application/json',
    'Accept': '*/*',
  };
  Future<void> login(String username, String password) async {
    emit(loginLoading());
    try {
      final response = await _dio.post(
        '${Constant.baseUrl}authentication/login',
        options: Options(headers: _headers),
        data: {'email': username, 'password': password},
      );

      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(response.data);
        saveUserData(loginResponse);
        await _sendFcmToken();
        emit(loginSuccess(loginResponse: loginResponse));
      } else {
        emit(loginError(error: 'خطأ في تسجيل الدخول'));
      }
    } catch (e) {
      emit(loginError(error: _parseError(e)));
    }
  }

  Future<void> googleSignInMethod() async {
    emit(loginLoading());
    try {
      await googleSignIn.signOut();
      final GoogleSignInAccount? account = await googleSignIn.signIn();

      if (account == null) {
        emit(loginError(error: 'تم إلغاء تسجيل الدخول'));
        return;
      }

      final auth = await account.authentication;
      final idToken = auth.idToken;

      if (idToken == null || idToken.isEmpty) {
        emit(loginError(error: 'Google configuration error'));
        return;
      }

      final response = await _dio.post(
        '${Constant.baseUrl}authentication/login-google',
        data: {'idToken': idToken},
        options: Options(headers: _headers),
      );

      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(response.data);
        saveUserData(loginResponse);
        await _sendFcmToken();
        emit(loginSuccess(loginResponse: loginResponse));
      } else {
        emit(loginError(error: 'API Error: ${response.statusCode}'));
      }
    } catch (e) {
      await googleSignIn.signOut();
      emit(loginError(error: _parseError(e)));
    }
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String email,
    required String password,
  }) async {
    emit(RegisterLoading());
    try {
      print(" REGISTER REQUEST: $email");
      print(" URL: ${Constant.baseUrl}authentication/register");

      final response = await _dio.post(
        '${Constant.baseUrl}authentication/register',
        options: Options(headers: _headers),
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'phoneNumber': phoneNumber,
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        emit(RegisterSuccess(email: email));
      } else {
        emit(RegisterError(error: 'خطأ في إنشاء الحساب'));
      }
    } catch (e) {
      print(" REGISTER ERROR: $e");
      if (e is DioException) {
        print(" STATUS: ${e.response?.statusCode}");
        print(" DATA: ${e.response?.data}");
        print(" MESSAGE: ${e.message}");
      }
      emit(RegisterError(error: _parseError(e)));
    }
  }


  Future<void> verifyEmail({
    required String email,
    required String code,
  }) async {
    emit(VerifyEmailLoading());
    try {
      final response = await _dio.post(
        '${Constant.baseUrl}authentication/email/verify',
        options: Options(headers: _headers),
        data: {'email': email, 'code': code},
      );

      if (response.statusCode == 200) {
        emit(VerifyEmailSuccess());
      } else {
        emit(VerifyEmailError(error: 'كود التحقق غير صحيح'));
      }
    } catch (e) {
      emit(VerifyEmailError(error: _parseError(e)));
    }
  }

  Future<void> resendOtp({required String email}) async {
    emit(ResendOtpLoading());
    try {
      final response = await _dio.post(
        '${Constant.baseUrl}authentication/email/resend-otp',
        options: Options(headers: _headers),
        data: {'email': email},
      );

      if (response.statusCode == 200) {
        emit(ResendOtpSuccess());
      } else {
        emit(ResendOtpError(error: 'فشل إعادة الإرسال'));
      }
    } catch (e) {
      emit(ResendOtpError(error: _parseError(e)));
    }
  }

  Future<void> forgotPasswordSendOtp({required String email}) async {
    emit(ForgotPasswordSendOtpLoading());
    try {
      print(" FORGOT PASSWORD REQUEST: $email");
      print(" URL: ${Constant.baseUrl}authentication/forgot-password/send-otp");

      final response = await _dio.post(
        '${Constant.baseUrl}authentication/forgot-password/send-otp',
        options: Options(headers: _headers),
        data: {'email': email},
      );

      print(" FORGOT STATUS: ${response.statusCode}");
      print(" FORGOT RESPONSE: ${response.data}");

      if (response.statusCode == 200) {
        emit(ForgotPasswordSendOtpSuccess(email: email));
      } else {
        emit(ForgotPasswordSendOtpError(error: 'البريد الإلكتروني غير موجود'));
      }
    } catch (e) {
      print(" FORGOT ERROR: $e");
      if (e is DioException) {
        print(" STATUS: ${e.response?.statusCode}");
        print(" DATA: ${e.response?.data}");
        print(" MESSAGE: ${e.message}");
      }
      emit(ForgotPasswordSendOtpError(error: _parseError(e)));
    }
  }

  Future<void> forgotPasswordVerifyOtp({
    required String email,
    required String code,
  }) async {
    emit(ForgotPasswordVerifyOtpLoading());
    try {
      final response = await _dio.post(
        '${Constant.baseUrl}authentication/forgot-password/verify-otp',
        options: Options(headers: _headers),
        data: {'email': email, 'code': code},
      );

      if (response.statusCode == 200) {
        final resetToken = response.data['resetToken']?.toString() ?? '';
        emit(ForgotPasswordVerifyOtpSuccess(email: email, resetToken: resetToken));
      } else {
        emit(ForgotPasswordVerifyOtpError(error: 'كود التحقق غير صحيح'));
      }
    } catch (e) {
      emit(ForgotPasswordVerifyOtpError(error: _parseError(e)));
    }
  }

  Future<void> resetPassword({
    required String email,
    required String resetToken,
    required String newPassword,
  }) async {
    emit(ResetPasswordLoading());
    try {
      final response = await _dio.post(
        '${Constant.baseUrl}authentication/forgot-password/reset',
        options: Options(headers: _headers),
        data: {
          'email': email,
          'resetToken': resetToken,
          'newPassword': newPassword,
        },
      );

      if (response.statusCode == 200) {
        emit(ResetPasswordSuccess());
      } else {
        emit(ResetPasswordError(error: 'فشل تغيير كلمة المرور'));
      }
    } catch (e) {
      emit(ResetPasswordError(error: _parseError(e)));
    }
  }
  Future<void> logout() async {
    emit(LogoutLoading());
    try {
      final token = CacheHelper().getData(key: 'token');
      final refreshToken = CacheHelper().getData(key: 'refreshToken');

      if (token != null && refreshToken != null) {
        await _dio.post(
          '${Constant.baseUrl}authentication/revoke-refresh-token',
          options: Options(headers: _headers),
          data: {
            'token': token,
            'refreshToken': refreshToken,
          },
        );
      }
    } catch (e) {
      print("LOGOUT API ERROR: $e");
    } finally {
      clearUserData();
      await googleSignIn.signOut();
      emit(LogoutSuccess());
    }
  }

  Future<bool> refreshToken() async {
    try {
      final token = CacheHelper().getData(key: 'token');
      final refreshToken = CacheHelper().getData(key: 'refreshToken');
      final expirationStr = CacheHelper().getData(key: 'refreshTokenExpiration');

      if (token == null || refreshToken == null) return false;

      if (expirationStr != null) {
        final expiration = DateTime.tryParse(expirationStr.toString());
        if (expiration != null && DateTime.now().isAfter(expiration)) {
          print("REFRESH TOKEN EXPIRED ");
          clearUserData();
          return false;
        }
      }

      final response = await _dio.post(
        '${Constant.baseUrl}authentication/refresh-token',
        options: Options(headers: _headers),
        data: {'token': token, 'refreshToken': refreshToken},
      );

      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(response.data);
        saveUserData(loginResponse);
        print("TOKEN REFRESHED ✅");
        return true;
      } else {
        clearUserData();
        return false;
      }
    } catch (e) {
      print("REFRESH TOKEN ERROR: $e");
      clearUserData();
      return false;
    }
  }


  Future<void> _sendFcmToken() async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        await notificationCubit.sendFcmToken(fcmToken);
        print("FCM SENT SUCCESS");
      }
    } catch (e) {
      print("FCM SEND ERROR: $e");
    }
  }

  String _parseError(dynamic e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map) {
        return data['message']?.toString() ??
            data['error']?.toString() ??
            data['title']?.toString() ??
            'حدث خطأ، حاول مرة أخرى';
      }
      return e.message ?? 'حدث خطأ، حاول مرة أخرى';
    }
    return e.toString();
  }

  void saveUserData(LoginResponse loginResponse) {
    CacheHelper().saveData(key: 'token', value: loginResponse.token);
    CacheHelper().saveData(key: 'refreshToken', value: loginResponse.refreshToken);
    CacheHelper().saveData(
        key: 'refreshTokenExpiration',
        value: loginResponse.refreshTokenExpiration);
    CacheHelper().saveData(key: 'id', value: loginResponse.id);
    CacheHelper().saveData(key: 'email', value: loginResponse.email);
    CacheHelper().saveData(key: 'firstName', value: loginResponse.firstName);
    CacheHelper().saveData(key: 'lastName', value: loginResponse.lastName);

    // // ── حقول جديدة لو موجودين في الـ response ──
    // if (loginResponse.phoneNumber != null) {
    //   CacheHelper().saveData(key: 'phoneNumber', value: loginResponse.phoneNumber);
    }
  }

  void clearUserData() {
    const keys = [
      'token',
      'refreshToken',
      'refreshTokenExpiration',
      'id',
      'email',
      'firstName',
      'lastName',
      'phoneNumber',
    ];
    for (final key in keys) {
      CacheHelper().removeData(key: key);
    }
  }
