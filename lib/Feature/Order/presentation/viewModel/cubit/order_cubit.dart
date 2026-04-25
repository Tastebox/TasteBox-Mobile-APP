import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:tasteify/Core/cache/cache_helper.dart';
import 'package:tasteify/Core/utils/constant.dart';
import 'package:tasteify/Feature/Order/presentation/viewModel/model/order_model.dart';

part 'order_state.dart';

class OrderCubit extends Cubit<OrderState> {
  OrderCubit() : super(OrderInitial());

  final _dio = Dio();

  Map<String, String> get _authHeaders => {
    'Content-Type': 'application/json',
    'Accept': '*/*',
    'Authorization': 'Bearer ${CacheHelper().getData(key: 'token')}',
  };

  Future<void> getPaymentMethods() async {
    emit(PaymentMethodsLoading());
    try {
      print("📤 GET PAYMENT METHODS");
      final response = await _dio.get(
        '${Constant.baseUrl}orders/payment-method',
        options: Options(headers: _authHeaders),
      );
      print("✅ PAYMENT METHODS STATUS: ${response.statusCode}");
      print("✅ PAYMENT METHODS DATA: ${response.data}");

      if (response.statusCode == 200) {
        final methods = (response.data as List)
            .map((e) => PaymentMethod.fromJson(e))
            .toList();
        emit(PaymentMethodsSuccess(paymentMethods: methods));
      } else {
        emit(PaymentMethodsError(error: 'فشل تحميل طرق الدفع'));
      }
    } catch (e) {
      print("❌ PAYMENT METHODS ERROR: $e");
      emit(PaymentMethodsError(error: _parseError(e)));
    }
  }


  Future<void> createOrder({
    required String paymentMethod,
    required int addressId,
    String? notes,
  }) async {
    emit(CreateOrderLoading());
    try {
      print("📤 CREATE ORDER: paymentMethod=$paymentMethod, addressId=$addressId");
      final response = await _dio.post(
        '${Constant.baseUrl}orders',
        options: Options(headers: _authHeaders),
        data: {
          'paymentMethod': paymentMethod,
          'addressId': addressId,
          'notes': notes ?? '',
        },
      );
      print("✅ CREATE ORDER STATUS: ${response.statusCode}");
      print("✅ CREATE ORDER DATA: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        emit(CreateOrderSuccess());
      } else {
        emit(CreateOrderError(error: 'فشل إنشاء الطلب'));
      }
    } catch (e) {
      print("❌ CREATE ORDER ERROR: $e");
      if (e is DioException) {
        print("❌ STATUS: ${e.response?.statusCode}");
        print("❌ DATA: ${e.response?.data}");
      }
      emit(CreateOrderError(error: _parseError(e)));
    }
  }


  Future<void> getOrders() async {
    emit(GetOrdersLoading());
    try {
      print("📤 GET ORDERS");
      final response = await _dio.get(
        '${Constant.baseUrl}orders',
        options: Options(headers: _authHeaders),
      );
      print("✅ GET ORDERS STATUS: ${response.statusCode}");
      print("✅ GET ORDERS DATA: ${response.data}");

      if (response.statusCode == 200) {
        final orders = (response.data as List)
            .map((e) => Order.fromJson(e))
            .toList();
        emit(GetOrdersSuccess(orders: orders));
      } else {
        emit(GetOrdersError(error: 'فشل تحميل الطلبات'));
      }
    } catch (e) {
      print("❌ GET ORDERS ERROR: $e");
      emit(GetOrdersError(error: _parseError(e)));
    }
  }

  Future<void> getOrderById(int orderId) async {
    emit(GetOrderByIdLoading());
    try {
      print("📤 GET ORDER BY ID: $orderId");
      final response = await _dio.get(
        '${Constant.baseUrl}orders/$orderId',
        options: Options(headers: _authHeaders),
      );
      print("✅ GET ORDER STATUS: ${response.statusCode}");
      print("✅ GET ORDER DATA: ${response.data}");

      if (response.statusCode == 200) {
        final order = Order.fromJson(response.data);
        emit(GetOrderByIdSuccess(order: order));
      } else {
        emit(GetOrderByIdError(error: 'فشل تحميل الطلب'));
      }
    } catch (e) {
      print("❌ GET ORDER BY ID ERROR: $e");
      emit(GetOrderByIdError(error: _parseError(e)));
    }
  }


  Future<void> cancelOrder(int orderId) async {
    emit(CancelOrderLoading());
    try {
      print("📤 CANCEL ORDER: $orderId");
      final response = await _dio.put(
        '${Constant.baseUrl}orders/$orderId/cancel',
        options: Options(headers: _authHeaders),
      );
      print("✅ CANCEL ORDER STATUS: ${response.statusCode}");

      if (response.statusCode == 200) {
        emit(CancelOrderSuccess());
        await getOrderById(orderId);
      } else {
        emit(CancelOrderError(error: 'فشل إلغاء الطلب'));
      }
    } catch (e) {
      print("❌ CANCEL ORDER ERROR: $e");
      emit(CancelOrderError(error: _parseError(e)));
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
}