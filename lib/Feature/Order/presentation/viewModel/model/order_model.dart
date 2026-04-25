class PaymentMethod {
  final int id;
  final String name;

  PaymentMethod({required this.id, required this.name});

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => PaymentMethod(
    id: json['id'],
    name: json['name'],
  );
}

class OrderItem {
  final int productId;
  final String productName;
  final int quantity;
  final double price;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['productId'],
    productName: json['productName'],
    quantity: json['quantity'],
    price: (json['price'] as num).toDouble(),
  );
}

class Order {
  final int id;
  final String status;
  final String paymentMethod;
  final double totalPrice;
  final String? notes;
  final List<OrderItem> items;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.status,
    required this.paymentMethod,
    required this.totalPrice,
    this.notes,
    required this.items,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'],
    status: json['status'] ?? '',
    paymentMethod: json['paymentMethod'] ?? '',
    totalPrice: (json['totalAmount'] as num).toDouble(),
    notes: json['notes'],
    items: (json['items'] as List<dynamic>? ?? [])
        .map((e) => OrderItem.fromJson(e))
        .toList(),
    createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
  );
}