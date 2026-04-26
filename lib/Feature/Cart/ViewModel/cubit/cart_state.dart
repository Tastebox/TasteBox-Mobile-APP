part of 'cart_cubit.dart';

@immutable
sealed class CartState {}

final class CartInitial extends CartState {}

final class CartLoading extends CartState {}

abstract class CartDataState extends CartState {
  final CartModel cart;
  CartDataState({required this.cart});
}

final class CartLoaded extends CartDataState {
  CartLoaded({required super.cart});
}

final class AddToCartSuccess extends CartDataState {
  AddToCartSuccess({required super.cart});
}

final class AddToCartFailure extends CartState {
  final String errorMessage;
  AddToCartFailure({required this.errorMessage});
}

final class CartCountLoaded extends CartState {
  final int count;
  CartCountLoaded({required this.count});
}

final class CartFailure extends CartState {
  final String errorMessage;
  CartFailure({required this.errorMessage});
}
