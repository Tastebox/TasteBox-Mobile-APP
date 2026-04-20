import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:tasteify/Core/cache/cache_helper.dart';
import 'package:tasteify/Core/utils/constant.dart';
import 'package:tasteify/Feature/address/viewModel/model/addressModel.dart';

part 'address_state.dart';

class AddressCubit extends Cubit<AddressState> {
  AddressCubit() : super(AddressInitial());

  final Dio _dio = Dio();
  final String _baseUrl = "${Constant.baseUrl}me/addresses";

  List<AddressModel>? _cachedAddresses;

  Future<String?> _getToken() async {
    final token = await CacheHelper().getData(key: 'token');
    if (token == null) {
      emit(AddressFailure(errorMessage: 'Token not found'));
    }
    return token;
  }

  Options _authOptions(String token) => Options(
    headers: {
      'Authorization': 'Bearer $token',
      'accept': '*/*',
    },
  );

  Future<void> getAddresses({bool refresh = false}) async {
    if (_cachedAddresses != null && !refresh) {
      emit(AddressLoaded(addresses: _cachedAddresses!));
      return;
    }

    try {
      final token = await _getToken();
      if (token == null) return;

      emit(AddressLoading());

      final response =
      await _dio.get(_baseUrl, options: _authOptions(token));

      if (response.statusCode == 200) {
        final data = response.data as List;

        _cachedAddresses =
            data.map((e) => AddressModel.fromJson(e)).toList();

        emit(AddressLoaded(addresses: _cachedAddresses!));
      } else {
        emit(AddressFailure(
            errorMessage: 'Error: ${response.statusCode}'));
      }
    } catch (e) {
      emit(AddressFailure(errorMessage: e.toString()));
    }
  }
  Future<void> addAddress(AddressModel address) async {
    try {
      final token = await _getToken();
      if (token == null) return;

      emit(AddressLoading());

      final response = await _dio.post(
        _baseUrl,
        data: {
          "street": address.street,
          "city": address.city,
          "state": address.state,
          "zipCode": address.zipCode,
          "buildingNumber": address.buildingNumber,
          "floor": address.floor,
          "apartment": address.apartment,
          "landmark": address.landmark,
          "phoneNumber": address.phoneNumber,
          "isDefault": address.isDefault,
        },
        options: _authOptions(token),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await getAddresses(refresh: true);
      } else {
        emit(AddressFailure(errorMessage: 'فشل في إضافة العنوان'));
      }
    } catch (e) {
      emit(AddressFailure(errorMessage: e.toString()));
    }
  }
  Future<void> updateAddress(int id, AddressModel address) async {
    try {
      final token = await _getToken();
      if (token == null) return;

      emit(AddressLoading());

      final response = await _dio.put(
        "$_baseUrl/$id",
        data: {
          "street": address.street,
          "city": address.city,
          "state": address.state,
          "zipCode": address.zipCode,
          "buildingNumber": address.buildingNumber,
          "floor": address.floor,
          "apartment": address.apartment,
          "landmark": address.landmark,
          "phoneNumber": address.phoneNumber,
          "isDefault": address.isDefault,
        },
        options: _authOptions(token),
      );

      if (response.statusCode == 200) {
        await getAddresses(refresh: true);
      } else {
        emit(AddressFailure(errorMessage: 'فشل في تعديل العنوان'));
      }
    } catch (e) {
      emit(AddressFailure(errorMessage: e.toString()));
    }
  }
  Future<void> deleteAddress(int id) async {
    try {
      final token = await _getToken();
      if (token == null) return;

      await _dio.delete("$_baseUrl/$id", options: _authOptions(token));

      await getAddresses(refresh: true);
    } catch (e) {
      emit(AddressFailure(errorMessage: e.toString()));
    }
  }
  Future<void> setDefaultAddress(int id) async {
    try {
      final token = await _getToken();
      if (token == null) return;

      await _dio.put(
        "$_baseUrl/$id/set-default",
        options: _authOptions(token),
      );

      await getAddresses(refresh: true);
    } catch (e) {
      emit(AddressFailure(errorMessage: e.toString()));
    }
  }
}