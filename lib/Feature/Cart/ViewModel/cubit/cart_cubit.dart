import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:tasteify/Core/cache/cache_helper.dart';
import 'package:tasteify/Core/utils/constant.dart';
import 'package:tasteify/Feature/Cart/ViewModel/Model/cartModel.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitial());

  final Dio _dio = Dio();
  final String _baseUrl = "${Constant.baseUrl}cart";
  CartModel? _cachedCart;

  Future<String?> _getToken() async {
    final token = await CacheHelper().getData(key: 'token');
    if (token == null) emit(CartFailure(errorMessage: 'Token not found'));
    return token;
  }

  Options _authOptions(String token) => Options(
    headers: {
      'Authorization': 'Bearer $token',
      'accept': '*/*',
      'Content-Type': 'application/json',
    },
  );

  Future<void> getCart({bool refresh = false, bool showLoading = true}) async {
    if (_cachedCart != null && !refresh) {
      emit(CartLoaded(cart: _cachedCart!));
      return;
    }

    try {
      final token = await _getToken();
      if (token == null) return;

      if (showLoading) emit(CartLoading());

      final response = await _dio.get(_baseUrl, options: _authOptions(token));

      if (response.statusCode == 200) {
        _cachedCart = CartModel.fromJson(response.data);
        emit(CartLoaded(cart: _cachedCart!));
      } else {
        emit(CartFailure(errorMessage: 'Error: ${response.statusCode}'));
      }
    } catch (e) {
      emit(CartFailure(errorMessage: e.toString()));
    }
  }

  Future<void> addToCart(int productId, double quantity) async {
    try {
      final token = await _getToken();
      if (token == null) return;

      final response = await _dio.post(
        "$_baseUrl/items",
        data: {'productId': productId, 'quantity': quantity},
        options: _authOptions(token),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        emit(AddToCartSuccess());
        _cachedCart = CartModel.fromJson(response.data);
        emit(CartLoaded(cart: _cachedCart!));
      } else {
        emit(AddToCartFailure(errorMessage: 'حدث خطأ المنتج متضافش ف السلة'));
      }
    } catch (e) {
      emit(AddToCartFailure(errorMessage: 'حدث خطأ المنتج متضافش ف السلة'));
    }
  }

  Future<void> updateCartItem(int itemId, double quantity) async {
    try {
      final token = await _getToken();
      if (token == null) return;

      final response = await _dio.put(
        "$_baseUrl/items/$itemId",
        data: {'quantity': quantity},
        options: _authOptions(token),
      );

      if (response.statusCode == 200) {
        _cachedCart = CartModel.fromJson(response.data);
        emit(CartLoaded(cart: _cachedCart!));
      } else {
        emit(CartFailure(errorMessage: 'حدث خطأ في تحديث الكمية'));
      }
    } catch (e) {
      emit(CartFailure(errorMessage: e.toString()));
    }
  }

  Future<void> removeCartItem(int itemId) async {
    final currentState = state;
    CartModel? previousCart;

    // Optimistic UI Update
    if (currentState is CartLoaded) {
      previousCart = currentState.cart;
      final updatedItems = currentState.cart.items.where((item) => item.id != itemId).toList();
      final updatedCart = CartModel(
        id: currentState.cart.id,
        userId: currentState.cart.userId,
        itemsCount: updatedItems.length,
        items: updatedItems,
        totalAmount: updatedItems.fold(0, (sum, item) => sum + item.subtotal),
      );
      _cachedCart = updatedCart;
      emit(CartLoaded(cart: updatedCart));
    }

    try {
      final token = await _getToken();
      if (token == null) return;

      final response = await _dio.delete("$_baseUrl/items/$itemId", options: _authOptions(token));

      if (response.statusCode == 200 || response.statusCode == 204) {
        await getCart(refresh: true, showLoading: false);
      } else {
        if (previousCart != null) {
          _cachedCart = previousCart;
          emit(CartLoaded(cart: previousCart));
        }
        emit(CartFailure(errorMessage: 'فشل في حذف المنتج من السلة'));
      }
    } catch (e) {
      if (previousCart != null) {
        _cachedCart = previousCart;
        emit(CartLoaded(cart: previousCart));
      }
      emit(CartFailure(errorMessage: e.toString()));
    }
  }

  Future<void> removeFromCartByProductId(int productId) async {
    if (_cachedCart == null) {
      await getCart();
    }
    
    if (_cachedCart == null) return;

    try {
      final itemToRemove = _cachedCart!.items.firstWhere(
        (item) => item.productId == productId,
      );
      await removeCartItem(itemToRemove.id);
    } catch (e) {
      // Item not found
    }
  }

  Future<void> clearCart() async {
    try {
      final token = await _getToken();
      if (token == null) return;

      await _dio.delete("$_baseUrl/clear", options: _authOptions(token));

      _cachedCart = CartModel.empty();
      emit(CartLoaded(cart: _cachedCart!));
    } catch (e) {
      emit(CartFailure(errorMessage: e.toString()));
    }
  }

  Future<void> getCartCount() async {
    try {
      final token = await _getToken();
      if (token == null) return;

      final response = await _dio.get(
        "$_baseUrl/items/count",
        options: _authOptions(token),
      );

      if (response.statusCode == 200) {
        emit(CartCountLoaded(count: (response.data['count'] as num).toInt()));
      } else {
        emit(CartFailure(errorMessage: 'Error: ${response.statusCode}'));
      }
    } catch (e) {
      emit(CartFailure(errorMessage: e.toString()));
    }
  }
}
