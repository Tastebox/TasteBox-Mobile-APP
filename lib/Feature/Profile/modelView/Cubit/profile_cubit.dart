import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:tasteify/Core/cache/cache_helper.dart';
import 'package:tasteify/Core/utils/constant.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial());

  final Dio _dio = Dio();

  String _baseUrl = "${Constant.baseUrl}me";

  Future<String?> _getToken() async {
    return await CacheHelper().getData(key: 'token');
  }

  Options _options(String token) => Options(
    headers: {
      'Authorization': 'Bearer $token',
      'accept': '*/*',
      'Content-Type': 'application/json',
    },
  );

  Future<void> getProfile() async {
    emit(ProfileLoading());

    try {
      final token = await _getToken();
      if (token == null) {
        emit(ProfileFailure("Token not found"));
        return;
      }

      final response = await _dio.get(
        "$_baseUrl",
        options: _options(token),
      );

      final data = response.data;
      print(data);
      CacheHelper().saveData(key: 'email', value: data['email']);
      CacheHelper().saveData(key: 'firstName', value: data['firstName']);
      CacheHelper().saveData(key: 'lastName', value: data['lastName']);
      CacheHelper().saveData(key: 'phoneNumber', value: data['phoneNumber']);
      CacheHelper().saveData(key: 'userName', value: data['userName']);
      emit(ProfileLoaded(
        userName: data['userName'] ?? '',
        email: data['email'] ?? '',
        firstName: data['firstName'] ?? '',
        lastName: data['lastName'] ?? '',
        phoneNumber: data['phoneNumber'] ?? '',
      ));
    } catch (e) {
      emit(ProfileFailure(e.toString()));
    }
  }
  Future<void> loadCachedProfile() async {
    final firstName = CacheHelper().getData(key: 'firstName');
    final lastName = CacheHelper().getData(key: 'lastName');
    final email = CacheHelper().getData(key: 'email');
    final phone = CacheHelper().getData(key: 'phoneNumber');
    final userName = CacheHelper().getData(key: 'userName');

    if (firstName != null && email != null) {
      emit(ProfileLoaded(
        userName: userName ?? '',
        email: email ?? '',
        firstName: firstName ?? '',
        lastName: lastName ?? '',
        phoneNumber: phone ?? '',
      ));
    } else {
      await getProfile();
    }
  }
  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String userName,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) return;

      await _dio.put(
        "${Constant.baseUrl}me/info",
        data: {
          "firstName": firstName,
          "lastName": lastName,
          "phoneNumber": phoneNumber,
          "userName": userName,
        },
        options: _options(token),
      );

      await getProfile();
    } catch (e) {
      emit(ProfileFailure(e.toString()));
    }
  }
}