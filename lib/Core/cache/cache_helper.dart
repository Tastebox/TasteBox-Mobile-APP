import 'package:shared_preferences/shared_preferences.dart';

class CacheHelper {
  static late SharedPreferences sharedPreferences;

  init() async {
    sharedPreferences = await SharedPreferences.getInstance();
  }

  String? getDataString({required String key}) {
    return sharedPreferences.getString(key);
  }

  Future<bool> saveData({required String key, required dynamic value}) async {
    if (value is bool) {
      return await sharedPreferences.setBool(key, value);
    }

    if (value is String) {
      return await sharedPreferences.setString(key, value);
    }

    if (value is int) {
      return await sharedPreferences.setInt(key, value);
    }
    
    if (value is double) {
      return await sharedPreferences.setDouble(key, value);
    }

    // التعامل مع الـ DateTime بتحويله لنص
    if (value is DateTime) {
      return await sharedPreferences.setString(key, value.toIso8601String());
    }

    return false;
  }

  dynamic getData({required String key}) {
    return sharedPreferences.get(key);
  }

  Future<bool> removeData({required String key}) async {
    return await sharedPreferences.remove(key);
  }

  Future<bool> containsKey({required String key}) async {
    return sharedPreferences.containsKey(key);
  }

  Future<bool> clearData({required String key}) async {
    return sharedPreferences.clear();
  }

  Future<dynamic> put({
    required String key,
    required dynamic value,
  }) async {
    if (value is String) {
      return await sharedPreferences.setString(key, value);
    } else if (value is bool) {
      return await sharedPreferences.setBool(key, value);
    } else if (value is int) {
      return await sharedPreferences.setInt(key, value);
    } else if (value is double) {
      return await sharedPreferences.setDouble(key, value);
    } else if (value is DateTime) {
      return await sharedPreferences.setString(key, value.toIso8601String());
    }
    return false;
  }

  Future<void> clearAllUserData() async {
    await removeData(key: 'token');
    await removeData(key: 'refreshToken');
    await removeData(key: 'refreshTokenExpiration');
    await removeData(key: 'id');
    await removeData(key: 'email');
    await removeData(key: 'firstName');
    await removeData(key: 'lastName');
  }
}
