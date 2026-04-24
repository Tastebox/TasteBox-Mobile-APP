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

  final GoogleSignIn googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    serverClientId:
    '814009228342-u2drm61p4vk5jr13jgfvri858upq6a34.apps.googleusercontent.com',
  );

  Future<void> login(String username, String password) async {
    emit(loginLoading());

    try {
      var response = await Dio().post(
        '${Constant.baseUrl}authentication/login',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': '*/*',
          },
        ),
        data: {
          'email': username,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        LoginResponse loginResponse = LoginResponse.fromJson(response.data);
        saveUserData(loginResponse);
        await _sendFcmToken();
        emit(loginSuccess(loginResponse: loginResponse));
      } else {
        emit(loginError(error: 'خطأ في تسجيل الدخول'));
      }
    } catch (e) {
      emit(loginError(error: e.toString()));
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

      final GoogleSignInAuthentication auth = await account.authentication;
      final idToken = auth.idToken;

      if (idToken == null || idToken.isEmpty) {
        emit(loginError(error: 'Google configuration error'));
        return;
      }

      final response = await Dio().post(
        '${Constant.baseUrl}authentication/login-google',
        data: {'idToken': idToken},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': '*/*',
          },
        ),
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
      emit(loginError(error: e.toString()));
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

  /// الـ refresh token الوحيد في التطبيق كله
  /// بيرجع true لو نجح، false لو فشل أو انتهت الصلاحية
  Future<bool> refreshToken() async {
    try {
      final token = CacheHelper().getData(key: 'token');
      final refreshToken = CacheHelper().getData(key: 'refreshToken');
      final expirationStr =
      CacheHelper().getData(key: 'refreshTokenExpiration');

      // لو مفيش tokens خالص
      if (token == null || refreshToken == null) return false;

      // تحقق من انتهاء صلاحية الـ refresh token قبل ما تبعت request
      if (expirationStr != null) {
        final expiration = DateTime.tryParse(expirationStr.toString());
        if (expiration != null && DateTime.now().isAfter(expiration)) {
          print("REFRESH TOKEN EXPIRED ❌");
          clearUserData();
          return false;
        }
      }

      final response = await Dio().post(
        '${Constant.baseUrl}authentication/refresh-token',
        data: {
          "token": token,
          "refreshToken": refreshToken,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': '*/*',
          },
        ),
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

  void saveUserData(LoginResponse loginResponse) {
    CacheHelper().saveData(key: 'token', value: loginResponse.token);
    CacheHelper()
        .saveData(key: 'refreshToken', value: loginResponse.refreshToken);
    CacheHelper().saveData(
        key: 'refreshTokenExpiration',
        value: loginResponse.refreshTokenExpiration);
    CacheHelper().saveData(key: 'id', value: loginResponse.id);
    CacheHelper().saveData(key: 'email', value: loginResponse.email);
    CacheHelper().saveData(key: 'firstName', value: loginResponse.firstName);
    CacheHelper().saveData(key: 'lastName', value: loginResponse.lastName);
  }

  void clearUserData() {
    CacheHelper().removeData(key: 'token');
    CacheHelper().removeData(key: 'refreshToken');
    CacheHelper().removeData(key: 'refreshTokenExpiration');
    CacheHelper().removeData(key: 'id');
    CacheHelper().removeData(key: 'email');
    CacheHelper().removeData(key: 'firstName');
    CacheHelper().removeData(key: 'lastName');
  }
}