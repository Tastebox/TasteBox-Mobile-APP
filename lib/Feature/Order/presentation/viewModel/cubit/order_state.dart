part of 'order_cubit.dart';

abstract class OrderState {}

class OrderInitial extends OrderState {}

class PaymentMethodsLoading extends OrderState {}
class PaymentMethodsSuccess extends OrderState {
  final List<PaymentMethod> paymentMethods;
  PaymentMethodsSuccess({required this.paymentMethods});
}
class PaymentMethodsError extends OrderState {
  final String error;
  PaymentMethodsError({required this.error});
}

class CreateOrderLoading extends OrderState {}
class CreateOrderSuccess extends OrderState {}
class CreateOrderError extends OrderState {
  final String error;
  CreateOrderError({required this.error});
}

class GetOrdersLoading extends OrderState {}
class GetOrdersSuccess extends OrderState {
  final List<Order> orders;
  GetOrdersSuccess({required this.orders});
}
class GetOrdersError extends OrderState {
  final String error;
  GetOrdersError({required this.error});
}

class GetOrderByIdLoading extends OrderState {}
class GetOrderByIdSuccess extends OrderState {
  final Order order;
  GetOrderByIdSuccess({required this.order});
}
class GetOrderByIdError extends OrderState {
  final String error;
  GetOrderByIdError({required this.error});
}

class CancelOrderLoading extends OrderState {}
class CancelOrderSuccess extends OrderState {}
class CancelOrderError extends OrderState {
  final String error;
  CancelOrderError({required this.error});
}