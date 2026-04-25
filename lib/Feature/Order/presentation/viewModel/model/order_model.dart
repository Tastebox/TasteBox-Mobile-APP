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
    productId: json['productId'] ?? 0,
    productName: json['productName'] ?? '',
    quantity: (json['quantity'] as num?)?.toInt() ?? 0,
    price: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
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
  final int itemsCount;

  Order({
    required this.id,
    required this.status,
    required this.paymentMethod,
    required this.totalPrice,
    this.notes,
    required this.items,
    required this.createdAt,
    required this.itemsCount,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    var itemsList = <OrderItem>[];
    if (json['orderItems'] != null) {
      itemsList = (json['orderItems'] as List)
          .map((e) => OrderItem.fromJson(e))
          .toList();
    } else if (json['items'] != null) {
      itemsList = (json['items'] as List)
          .map((e) => OrderItem.fromJson(e))
          .toList();
    }

    return Order(
      id: json['id'],
      status: json['status'] ?? '',
      paymentMethod: json['paymentMethod'] ?? '',
      totalPrice: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      notes: json['notes'],
      items: itemsList,
      createdAt: DateTime.tryParse(json['orderDate'] ?? json['createdAt'] ?? '') ?? DateTime.now(),
      itemsCount: (json['itemsCount'] as num?)?.toInt() ?? itemsList.length,
    );
  }
}
