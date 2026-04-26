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
  CartModel? _currentCart;

  Future<String?> _getToken() async {
    final token = CacheHelper().getData(key: 'token');
    return token?.toString();
  }

  Options _authOptions(String token) => Options(
        headers: {
          'Authorization': 'Bearer $token',
          'accept': '*/*',
          'Content-Type': 'application/json',
        },
      );

  Future<void> getCart({bool showLoading = true}) async {
    try {
      final token = await _getToken();
      if (token == null) return;

      if (showLoading) emit(CartLoading());

      final response = await _dio.get(_baseUrl, options: _authOptions(token));

      if (response.statusCode == 200) {
        _currentCart = CartModel.fromJson(response.data);
        emit(CartLoaded(cart: _currentCart!));
      }
    } catch (e) {
      emit(CartFailure(errorMessage: e.toString()));
    }
  }

  Future<void> addToCart(int productId, double quantity) async {
    final previousCart = _currentCart;
    
    if (_currentCart != null) {
      final List<CartItem> updatedItems = List.from(_currentCart!.items);
      updatedItems.add(CartItem(
        id: -1, // ID مؤقت
        productId: productId,
        productName: '',
        productImage: '',
        quantity: quantity,
        unitPrice: 0,
        price: 0,
        subtotal: 0,
        unitName: '',
        unitSymbol: '',
        isWeighedProduct: false,
        availableStock: 0,
        minOrderQty: 0,
        maxOrderQty: 0,
      ));
      
      _currentCart = CartModel(
        id: _currentCart!.id,
        userId: _currentCart!.userId,
        itemsCount: _currentCart!.itemsCount + 1,
        totalAmount: _currentCart!.totalAmount,
        items: updatedItems,
      );
      emit(CartLoaded(cart: _currentCart!));
    }

    try {
      final token = await _getToken();
      if (token == null) return;

      await _dio.post(
        "$_baseUrl/items",
        data: {'productId': productId, 'quantity': quantity},
        options: _authOptions(token),
      );

      emit(AddToCartSuccess(cart: _currentCart!));
      await getCart(showLoading: false);
    } catch (e) {
      // لو فشل بنرجع السلة القديمة
      if (previousCart != null) {
        _currentCart = previousCart;
        emit(CartLoaded(cart: _currentCart!));
      }
      emit(AddToCartFailure(errorMessage: 'حدث خطأ أثناء الإضافة'));
    }
  }

  Future<void> removeFromCartByProductId(int productId) async {
    final previousCart = _currentCart;

    if (_currentCart != null) {
      // حذف لحظي من القائمة المحلية
      final updatedItems = _currentCart!.items.where((item) => item.productId != productId).toList();
      _currentCart = CartModel(
        id: _currentCart!.id,
        userId: _currentCart!.userId,
        itemsCount: updatedItems.length,
        totalAmount: _currentCart!.totalAmount,
        items: updatedItems,
      );
      emit(CartLoaded(cart: _currentCart!));
    }

    try {
      final token = await _getToken();
      if (token == null) return;

      // بنحتاج الـ ID الحقيقي من السلة الأصلية
      final response = await _dio.get(_baseUrl, options: _authOptions(token));
      final realCart = CartModel.fromJson(response.data);
      final item = realCart.items.firstWhere((e) => e.productId == productId);

      await _dio.delete("$_baseUrl/items/${item.id}", options: _authOptions(token));
      
      await getCart(showLoading: false);
    } catch (e) {
      if (previousCart != null) {
        _currentCart = previousCart;
        emit(CartLoaded(cart: _currentCart!));
      }
      emit(CartFailure(errorMessage: "فشل الحذف"));
    }
  }

  Future<void> updateCartItem(int itemId, double quantity) async {
    try {
      final token = await _getToken();
      if (token == null) return;

      await _dio.put(
        "$_baseUrl/items/$itemId",
        data: {'quantity': quantity},
        options: _authOptions(token),
      );

      await getCart(showLoading: false);
    } catch (e) {
      emit(CartFailure(errorMessage: e.toString()));
    }
  }

  Future<void> removeCartItem(int itemId) async {
    try {
      final token = await _getToken();
      if (token == null) return;

      await _dio.delete(
        "$_baseUrl/items/$itemId",
        options: _authOptions(token),
      );

      await getCart(showLoading: false);
    } catch (e) {
      emit(CartFailure(errorMessage: e.toString()));
    }
  }

  Future<void> clearCart() async {
    try {
      final token = await _getToken();
      if (token == null) return;

      _currentCart = CartModel.empty();
      emit(CartLoaded(cart: _currentCart!));

      await _dio.delete("$_baseUrl/clear", options: _authOptions(token));
      await getCart(showLoading: false);
    } catch (e) {
      getCart(showLoading: false);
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
      }
    } catch (e) {
      emit(CartFailure(errorMessage: e.toString()));
    }
  }
}
