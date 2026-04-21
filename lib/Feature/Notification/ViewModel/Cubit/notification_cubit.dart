import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:tasteify/Core/cache/cache_helper.dart';
import 'package:tasteify/Core/utils/constant.dart';

part 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit() : super(NotificationInitial());

  final Dio _dio = Dio();

  Future<String?> _getToken() async {
    return CacheHelper().getData(key: 'token');
  }

  Future<void> sendFcmToken(String fcmToken) async {
    try {
      final token = await _getToken();
      if (token == null) return;

      await _dio.post(
        "https://tastebox.runasp.net/api/users/save-token",
        data: {
          "fcmToken": fcmToken,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'accept': '*/*',
            'Content-Type': 'application/json',
          },
        ),
      );
    } catch (e) {
      print("FCM ERROR: $e");
    }
  }
}