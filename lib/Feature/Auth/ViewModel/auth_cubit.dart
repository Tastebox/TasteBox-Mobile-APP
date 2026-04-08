import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:meta/meta.dart';
import 'package:tasteify/Core/cache/cache_helper.dart';
import 'package:tasteify/Core/utils/constant.dart';
import 'package:tasteify/Feature/Auth/ViewModel/models/login.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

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
        _saveUserData(loginResponse);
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
      print(" Start Google Sign-In");

      await googleSignIn.signOut();

      final GoogleSignInAccount? account = await googleSignIn.signIn();

      if (account == null) {
        print(" User cancelled");
        emit(loginError(error: 'تم إلغاء تسجيل الدخول'));
        return;
      }

      print(" Logged in: ${account.email}");

      final GoogleSignInAuthentication auth = await account.authentication;

      print("AccessToken: ${auth.accessToken}");
      print("IDToken: ${auth.idToken}");

      final idToken = auth.idToken;

      if (idToken == null || idToken.isEmpty) {
        print(" ID Token null → check config");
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

      print(" Status: ${response.statusCode}");
      print(" Data: ${response.data}");

      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(response.data);
        _saveUserData(loginResponse);
        print(" Login success");
        emit(loginSuccess(loginResponse: loginResponse));
      } else {
        emit(loginError(error: 'API Error: ${response.statusCode}'));
      }
    } catch (e) {
      print(" Error: $e");
      await googleSignIn.signOut();
      emit(loginError(error: e.toString()));
    }
  }

  void _saveUserData(LoginResponse loginResponse) {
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
}